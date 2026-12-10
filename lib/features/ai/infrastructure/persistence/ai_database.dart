import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'ai_database.g.dart';

class AiProviderConnections extends Table {
  TextColumn get id => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AiModelDefinitions extends Table {
  TextColumn get connectionId => text()();
  TextColumn get modelId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {connectionId, modelId};
}

class AiAssistantProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get connectionId => text()();
  TextColumn get modelId => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AiConversations extends Table {
  TextColumn get id => text()();
  TextColumn get assistantId => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AiMessageRecords extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text()();

  /// 仅用于兼容历史查询/展示；库里按 ISO-8601 文本（UTC）存储。
  DateTimeColumn get createdAt => dateTime()();

  /// 微秒级时间戳（UTC epoch micros），消息排序与游标分页的唯一依据。
  ///
  /// 即使 [dateTime] 现在按文本存储，字符串排序仍有格式与精度上的边界，
  /// 这里额外落一列纯整数排序键：精确、可索引、不受时间字符串格式影响。
  /// 历史行由 v4 迁移回填。
  IntColumn get createdAtMicros => integer().withDefault(const Constant(0))();

  TextColumn get status => text()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 对话级上下文快照：一个对话（conversationId）一行，保存该对话内的
/// 上下文状态变量（会话规则、工具执行轨迹、任务状态、组装统计），
/// 使对话关闭或进程重启后重新进入仍能恢复上下文，且不跨对话混淆。
class AiConversationContexts extends Table {
  TextColumn get conversationId => text()();
  IntColumn get contextVersion => integer()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {conversationId};
}

class ScriptRuns extends Table {
  TextColumn get runId => text()();
  TextColumn get conversationId => text()();
  TextColumn get source => text()();
  TextColumn get scriptName => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get status => text()();

  @override
  Set<Column<Object>> get primaryKey => {runId};
}

class ScriptLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get runId => text()();
  TextColumn get conversationId => text()();
  TextColumn get source => text()();
  TextColumn get scriptName => text()();
  TextColumn get level => text()();
  TextColumn get message => text()();
  TextColumn get stackTrace => text()();
  DateTimeColumn get timestamp => dateTime()();
}

@DriftDatabase(
  tables: [
    AiProviderConnections,
    AiModelDefinitions,
    AiAssistantProfiles,
    AiConversations,
    AiMessageRecords,
    AiConversationContexts,
    ScriptRuns,
    ScriptLogs,
  ],
)
class AiDatabase extends _$AiDatabase {
  AiDatabase() : super(_openConnection());

  AiDatabase.forTesting(super.executor);

  /// 所有 [dateTime] 列一律以 ISO-8601 文本（UTC，`Z` 后缀）落库。
  ///
  /// 默认的 INTEGER(unix 秒) 只能精确到秒，同秒内多条记录排序会退化成按主键
  /// 随机顺序；换成文本后保留亚秒精度，且全部写 UTC 时字典序 == 时间序，
  /// 用 `ORDER BY` / `col < ?` 做排序与游标即可，库里也直接可读。
  ///
  /// 开启后历史数据必须由 schemaVersion 5 的迁移转成同样的文本表示，否则
  /// INTEGER 与 TEXT 混存会让比较彻底失真（SQLite 中 INTEGER 恒小于 TEXT）。
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  int get schemaVersion => 5;

  /// 建 script_logs 的两条索引。
  ///
  /// 必须使用 `IF NOT EXISTS`：DDL 是逐条自动提交的，一旦上一次建库/迁移在
  /// 「建完第一条索引、还没建第二条」时被中断（进程被杀、闪退），
  /// `PRAGMA user_version` 就不会被写入（停留在 0）。drift 下一次打开会把
  /// 版本 0 当成「全新库」重跑 onCreate，此时第一条裸 `CREATE INDEX` 会撞上
  /// 已存在的索引并抛 `index xxx already exists`，导致数据库永久无法打开。
  /// 加上 `IF NOT EXISTS` 后迁移是幂等的，可安全重跑并自动补齐缺失的索引。
  Future<void> _createScriptLogIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS script_logs_conversation_timestamp_idx '
      'ON script_logs (conversation_id, timestamp)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS script_logs_run_timestamp_idx '
      'ON script_logs (run_id, timestamp)',
    );
  }

  /// 把历史消息的秒级 createdAt 回填成微秒级的 [AiMessageRecords.createdAtMicros]。
  ///
  /// 旧行只存到秒，微秒精度只保留在 payloadJson 的 ISO 时间串里；不回填的话，
  /// 同一秒内的历史消息依旧并列，排序还是错的。
  ///
  /// 本步在 v5「秒转文本」之前执行，此时 created_at 仍是 INTEGER 秒；而
  /// [DriftDatabaseOptions.storeDateTimeAsText] 已开启，类型化 select 会把整数
  /// 当文本解析 DateTime 而出错，导致迁移中断、库永久打不开。
  /// 因此这里绕过类型映射，直接读写原始列值，且可安全重跑。
  Future<void> _backfillMessageCreatedAtMicros() async {
    final table = aiMessageRecords.actualTableName;
    final idCol = aiMessageRecords.id.name;
    final payloadCol = aiMessageRecords.payloadJson.name;
    final createdAtCol = aiMessageRecords.createdAt.name;
    final microsCol = aiMessageRecords.createdAtMicros.name;
    final rows = await customSelect(
      'SELECT "$idCol" AS id, "$payloadCol" AS payload, '
      '"$createdAtCol" AS created FROM "$table"',
    ).get();
    for (final row in rows) {
      final payload = row.data['payload'];
      final micros =
          (payload is String ? _extractCreatedAtMicros(payload) : null) ??
          _rawCreatedAtMicros(row.data['created']) ??
          0;
      await customUpdate(
        'UPDATE "$table" SET "$microsCol" = ? WHERE "$idCol" = ?',
        variables: [
          Variable<int>(micros),
          Variable<String>(row.read<String>('id')),
        ],
        updates: {aiMessageRecords},
      );
    }
  }

  /// 兼容 created_at 的两种历史存储：INTEGER（unix 秒）或 ISO-8601 文本。
  static int? _rawCreatedAtMicros(Object? raw) {
    if (raw is int) return raw * Duration.microsecondsPerSecond;
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc().microsecondsSinceEpoch;
    }
    return null;
  }

  /// 从消息 payload 的 `createdAt`（ISO-8601，带微秒）取出 epoch micros。
  static int? _extractCreatedAtMicros(String payloadJson) {
    try {
      final decoded = jsonDecode(payloadJson);
      if (decoded is! Map) return null;
      final raw = decoded['createdAt'];
      if (raw is! String) return null;
      return DateTime.tryParse(raw)?.toUtc().microsecondsSinceEpoch;
    } catch (_) {
      return null;
    }
  }

  /// 把已有的「unix 秒 INTEGER」DateTime 列原地改写成 ISO-8601 文本列。
  ///
  /// 走 [Migrator.alterTable] 重建表，这样列声明类型也会同步变成 TEXT，
  /// 索引/触发器由 drift 自动重建。
  ///
  /// 只开 [DriftDatabaseOptions.storeDateTimeAsText] 而不迁移数据的话，
  /// 旧行是 INTEGER、新行是 TEXT，SQLite 比较时 INTEGER 恒小于 TEXT，
  /// `ORDER BY created_at` 与 `timestamp < ?` 之类的游标/范围条件会全部失真。
  Future<void> _migrateDateTimesToText(Migrator migrator) async {
    await migrator.alterTable(
      TableMigration(
        aiProviderConnections,
        columnTransformer: {
          aiProviderConnections.updatedAt: _toIso8601Text(
            aiProviderConnections.updatedAt,
          ),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        aiModelDefinitions,
        columnTransformer: {
          aiModelDefinitions.updatedAt: _toIso8601Text(
            aiModelDefinitions.updatedAt,
          ),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        aiAssistantProfiles,
        columnTransformer: {
          aiAssistantProfiles.updatedAt: _toIso8601Text(
            aiAssistantProfiles.updatedAt,
          ),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        aiConversations,
        columnTransformer: {
          aiConversations.createdAt: _toIso8601Text(aiConversations.createdAt),
          aiConversations.updatedAt: _toIso8601Text(aiConversations.updatedAt),
          aiConversations.archivedAt: _toIso8601Text(
            aiConversations.archivedAt,
          ),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        aiMessageRecords,
        columnTransformer: {
          aiMessageRecords.createdAt: _toIso8601Text(
            aiMessageRecords.createdAt,
          ),
          // createdAtMicros 是 INTEGER，故意不放进 columnTransformer，
          // drift 会按列名原样拷贝，微秒排序键必须保持整数。
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        aiConversationContexts,
        columnTransformer: {
          aiConversationContexts.updatedAt: _toIso8601Text(
            aiConversationContexts.updatedAt,
          ),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        scriptRuns,
        columnTransformer: {
          scriptRuns.startedAt: _toIso8601Text(scriptRuns.startedAt),
          scriptRuns.finishedAt: _toIso8601Text(scriptRuns.finishedAt),
        },
      ),
    );
    await migrator.alterTable(
      TableMigration(
        scriptLogs,
        columnTransformer: {
          scriptLogs.timestamp: _toIso8601Text(scriptLogs.timestamp),
        },
      ),
    );
  }

  /// 构造「INTEGER(unix 秒) → ISO-8601 文本」的转换表达式。
  ///
  /// - `typeof(col) = 'integer'` 才转换，NULL 与其他类型原样保留，
  ///   迁移可安全重跑；
  /// - 末尾补 `000Z` 是有意的：文本模式下的新行由
  ///   [DateTime.toIso8601String] 写入，微秒非 0 时是 6 位小数
  ///   （`SS.mmmuuuZ`）。若这里只输出 3 位（`SS.mmmZ`），同一毫秒内
  ///   `'Z' > '0'` 会让旧行排到新行之后；补成 6 位后字符长度一致，
  ///   字典序才严格等于时间序。
  static Expression<String> _toIso8601Text(GeneratedColumn<DateTime> column) {
    final name = column.name;
    return CustomExpression<String>(
      "CASE WHEN typeof($name) = 'integer' "
      "THEN strftime('%Y-%m-%dT%H:%M:%f', $name, 'unixepoch') || '000Z' "
      'ELSE $name END',
    );
  }

  /// 查询表中是否已存在指定列，用于让加列迁移可重跑。
  Future<bool> _hasColumn(String table, String column) async {
    final rows = await customSelect('PRAGMA table_info("$table")').get();
    return rows.any((row) => row.read<String>('name') == column);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      // user_version 为 0 时 drift 会走 onCreate，此时库里可能已有上次被打断
      // 迁移留下的表；createAll() 生成的是 CREATE TABLE IF NOT EXISTS，安全。
      await migrator.createAll();
      await _createScriptLogIndexes();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(aiConversationContexts);
      }
      if (from < 3) {
        await migrator.createTable(scriptRuns);
        await migrator.createTable(scriptLogs);
        await _createScriptLogIndexes();
      }
      if (from < 4) {
        // 上次升级若在加列之后中断，列已存在但 user_version 未写入，
        // 下次打开会重跑本步；先查列是否存在，保证可安全重跑。
        final hasColumn = await _hasColumn(
          aiMessageRecords.actualTableName,
          aiMessageRecords.createdAtMicros.name,
        );
        if (!hasColumn) {
          await migrator.addColumn(
            aiMessageRecords,
            aiMessageRecords.createdAtMicros,
          );
        }
        await _backfillMessageCreatedAtMicros();
      }
      if (from < 5) {
        await _migrateDateTimesToText(migrator);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'jsxposedx_ai.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
