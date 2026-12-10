import 'package:JsxposedX/features/ai/domain/contracts/ai_chat_tool_handler.dart';
import 'package:JsxposedX/features/ai/domain/environments/ai_tool_runtime_context.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_context.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_tool_call.dart';

/// APK 逆向工具 handler 基类。
///
/// 运行时上下文见 [ApkReverseToolRuntimeContext]（ai_tool_runtime_context.dart）；
/// schema/handler/策略的配对注册见 AiToolRegistry。
/// 注意：handler 不允许内部 try/catch 吞错返回"失败"字符串，
/// 异常一律抛给 ToolExecutor 统一映射错误码（封装标准 §4.3）。
abstract class ApkReverseToolHandlerBase implements AiChatToolHandler {
  const ApkReverseToolHandlerBase(this.context);

  final ApkReverseToolRuntimeContext context;
}

class GetManifestToolHandler extends ApkReverseToolHandlerBase {
  const GetManifestToolHandler(super.context);

  @override
  String get toolName => 'get_manifest';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final manifest = await context.repo.parseManifest(context.sessionId);
    final apkContext = AiApkContext.fromManifest(manifest);
    return apkContext.toPromptText(isZh: context.isZh);
  }
}

class DecompileClassToolHandler extends ApkReverseToolHandlerBase {
  const DecompileClassToolHandler(super.context);

  @override
  String get toolName => 'decompile_class';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final className = call.getString('className');
    if (className.isEmpty) {
      throw ArgumentError('className 不能为空');
    }
    final source = await context.repo.decompileClass(
      context.sessionId,
      context.dexPaths,
      className,
    );
    // Kotlin 类的 @Metadata 注解携带上千字符的编码数据，对逆向无价值。
    return _stripKotlinMetadata(source);
  }
}

class GetSmaliToolHandler extends ApkReverseToolHandlerBase {
  const GetSmaliToolHandler(super.context);

  @override
  String get toolName => 'get_smali';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final className = call.getString('className');
    if (className.isEmpty) {
      throw ArgumentError('className 不能为空');
    }
    return context.repo.getClassSmali(
      context.sessionId,
      context.dexPaths,
      className,
    );
  }
}

class ListPackagesToolHandler extends ApkReverseToolHandlerBase {
  const ListPackagesToolHandler(super.context);

  @override
  String get toolName => 'list_packages';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final prefix = call.getString('prefix');
    final packages = await context.repo.getDexPackages(
      context.sessionId,
      context.dexPaths,
      prefix,
    );
    if (packages.isEmpty) {
      return '未找到子包 (prefix: "$prefix")';
    }
    return packages.join('\n');
  }
}

class ListClassesToolHandler extends ApkReverseToolHandlerBase {
  const ListClassesToolHandler(super.context);

  @override
  String get toolName => 'list_classes';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final packageName = call.getString('packageName');
    final classes = await context.repo.getDexClasses(
      context.sessionId,
      context.dexPaths,
      packageName,
    );
    if (classes.isEmpty) {
      return '未找到类 (package: "$packageName")';
    }

    final buffer = StringBuffer();
    for (final cls in classes) {
      final tags = <String>[];
      if (cls.isAbstract) tags.add('abstract');
      if (cls.isInterface) tags.add('interface');
      if (cls.isEnum) tags.add('enum');
      final tagStr = tags.isNotEmpty ? ' [${tags.join(", ")}]' : '';
      buffer.writeln(
        '${cls.className}$tagStr — ${cls.methodCount} methods, ${cls.fieldCount} fields',
      );
      if (cls.superClass != null && cls.superClass != 'java.lang.Object') {
        buffer.writeln('  extends ${cls.superClass}');
      }
      if (cls.interfaces.isNotEmpty) {
        final interfaces = cls.interfaces.whereType<String>().toList();
        if (interfaces.isNotEmpty) {
          buffer.writeln('  implements ${interfaces.join(", ")}');
        }
      }
    }
    return buffer.toString();
  }
}

class SearchClassesToolHandler extends ApkReverseToolHandlerBase {
  const SearchClassesToolHandler(super.context);

  @override
  String get toolName => 'search_classes';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final keyword = call.getString('keyword');
    if (keyword.isEmpty) {
      throw ArgumentError('keyword 不能为空');
    }
    final results = await context.repo.searchDexClasses(
      context.sessionId,
      context.dexPaths,
      keyword,
    );
    if (results.isEmpty) {
      return '未找到包含关键词 "$keyword" 的类';
    }

    final lowerKeyword = keyword.toLowerCase();
    final unique = results.toSet().toList(growable: false);
    final business = unique
        .where((name) => !_isNoiseClassName(name))
        .toList(growable: false);
    // 若全是系统/三方库类（例如分析系统 APK），退化为整体排序，不做过滤。
    final pool = business.isEmpty ? unique : business;

    final sorted = pool.toList()
      ..sort((a, b) {
        final diff = _classRelevance(b, lowerKeyword).compareTo(
          _classRelevance(a, lowerKeyword),
        );
        return diff != 0 ? diff : a.compareTo(b);
      });

    const maxShown = 40;
    final shown = sorted.take(maxShown).toList(growable: false);

    final buffer = StringBuffer();
    final filteredNote = business.isEmpty
        ? ''
        : '，剔除系统/三方库后 ${business.length} 个';
    buffer.writeln(
      '共找到 ${unique.length} 个匹配类$filteredNote'
      '，按相关度显示前 ${shown.length} 个：',
    );
    for (final name in shown) {
      buffer.writeln(name);
    }
    if (sorted.length > shown.length) {
      buffer.writeln(
        '\n[结果已截断] 另有 ${sorted.length - shown.length} 个未显示，'
        '请换更精确的关键词（如业务包名片段）缩小范围。',
      );
    }
    return buffer.toString();
  }
}

class ListApkFilesToolHandler extends ApkReverseToolHandlerBase {
  const ListApkFilesToolHandler(super.context);

  @override
  String get toolName => 'list_apk_files';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final path = call.getString('path');
    final items = await context.repo.getApkAssetsAt(context.sessionId, path);
    if (items.isEmpty) {
      return '目录为空: "$path"';
    }

    final buffer = StringBuffer();
    buffer.writeln('路径: "$path" 下共 ${items.length} 个条目：\n');
    for (final item in items) {
      if (item.isDirectory) {
        buffer.writeln('[DIR]  ${item.path}');
        continue;
      }
      final kb = item.size > 0
          ? ' (${(item.size / 1024).toStringAsFixed(1)}KB)'
          : '';
      buffer.writeln('[FILE] ${item.path}$kb');
    }
    return buffer.toString();
  }
}

class GetSoInfoToolHandler extends ApkReverseToolHandlerBase {
  const GetSoInfoToolHandler(super.context);

  @override
  String get toolName => 'get_so_info';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final soPath = call.getString('soPath');
    if (soPath.isEmpty) {
      throw ArgumentError('soPath 不能为空');
    }

    final header = await context.soDataSource.parseSoHeader(
      context.sessionId,
      soPath,
    );
    final deps = await context.soDataSource.getDependencies(
      context.sessionId,
      soPath,
    );
    final exportedSymbols = await context.soDataSource.getExportedSymbols(
      context.sessionId,
      soPath,
    );
    final importedSymbols = await context.soDataSource.getImportedSymbols(
      context.sessionId,
      soPath,
    );
    final jniFunctions = await context.soDataSource.getJniFunctions(
      context.sessionId,
      soPath,
    );

    final buffer = StringBuffer();
    buffer.writeln('SO 文件: $soPath');
    buffer.writeln('\n【ELF 头信息】');
    buffer.writeln('架构: ${header.machine}');
    buffer.writeln('类型: ${header.classType}');
    buffer.writeln('字节序: ${header.dataEncoding}');
    buffer.writeln('OS/ABI: ${header.osAbi}');
    buffer.writeln('文件类型: ${header.fileType}');
    buffer.writeln('入口点: 0x${header.entryPoint.toRadixString(16)}');

    if (deps.isNotEmpty) {
      buffer.writeln('\n【依赖库】(${deps.length}个)');
      for (final dep in deps) {
        buffer.writeln('  - ${dep.name}');
      }
    }

    buffer.writeln('\n【符号统计】');
    buffer.writeln('导出符号: ${exportedSymbols.length} 个');
    buffer.writeln('导入符号: ${importedSymbols.length} 个');
    buffer.writeln('JNI 函数: ${jniFunctions.length} 个');
    return buffer.toString();
  }
}

class SearchSoSymbolsToolHandler extends ApkReverseToolHandlerBase {
  const SearchSoSymbolsToolHandler(super.context);

  @override
  String get toolName => 'search_so_symbols';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final soPath = call.getString('soPath');
    final keyword = call.getString('keyword');
    if (soPath.isEmpty) {
      throw ArgumentError('soPath 不能为空');
    }
    if (keyword.isEmpty) {
      throw ArgumentError('keyword 不能为空');
    }

    final exported = await context.soDataSource.getExportedSymbols(
      context.sessionId,
      soPath,
    );
    final imported = await context.soDataSource.getImportedSymbols(
      context.sessionId,
      soPath,
    );
    final lowerKeyword = keyword.toLowerCase();
    final matchedExported = exported
        .where((symbol) => symbol.name.toLowerCase().contains(lowerKeyword))
        .take(50)
        .toList(growable: false);
    final matchedImported = imported
        .where((symbol) => symbol.name.toLowerCase().contains(lowerKeyword))
        .take(50)
        .toList(growable: false);

    if (matchedExported.isEmpty && matchedImported.isEmpty) {
      return '未找到包含关键词 "$keyword" 的符号';
    }

    final buffer = StringBuffer();
    buffer.writeln('搜索关键词: "$keyword"');
    if (matchedExported.isNotEmpty) {
      buffer.writeln('\n【导出符号】(${matchedExported.length}个)');
      for (final symbol in matchedExported) {
        buffer.writeln(symbol.name);
        buffer.writeln(
          '  类型: ${symbol.type}, 绑定: ${symbol.binding}, 地址: 0x${symbol.address.toRadixString(16)}',
        );
      }
    }
    if (matchedImported.isNotEmpty) {
      buffer.writeln('\n【导入符号】(${matchedImported.length}个)');
      for (final symbol in matchedImported) {
        buffer.writeln(symbol.name);
        buffer.writeln('  类型: ${symbol.type}, 绑定: ${symbol.binding}');
      }
    }
    return buffer.toString();
  }
}

class GetJniFunctionsToolHandler extends ApkReverseToolHandlerBase {
  const GetJniFunctionsToolHandler(super.context);

  @override
  String get toolName => 'get_jni_functions';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final soPath = call.getString('soPath');
    if (soPath.isEmpty) {
      throw ArgumentError('soPath 不能为空');
    }

    final jniFunctions = await context.soDataSource.getJniFunctions(
      context.sessionId,
      soPath,
    );
    if (jniFunctions.isEmpty) {
      return '未找到 JNI 函数';
    }

    final buffer = StringBuffer();
    buffer.writeln('共找到 ${jniFunctions.length} 个 JNI 函数：\n');
    for (final function in jniFunctions) {
      buffer.writeln('${function.javaClassName}.${function.javaMethod}');
      buffer.writeln('  符号: ${function.symbolName}');
      buffer.writeln('  地址: 0x${function.address.toRadixString(16)}');
      buffer.writeln('  类型: ${function.isDynamic ? "动态注册" : "静态注册"}');
      if (function.signature != null) {
        buffer.writeln('  签名: ${function.signature}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }
}

class SearchSoStringsToolHandler extends ApkReverseToolHandlerBase {
  const SearchSoStringsToolHandler(super.context);

  @override
  String get toolName => 'search_so_strings';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final soPath = call.getString('soPath');
    final keyword = call.getString('keyword');
    if (soPath.isEmpty) {
      throw ArgumentError('soPath 不能为空');
    }
    if (keyword.isEmpty) {
      throw ArgumentError('keyword 不能为空');
    }

    final strings = await context.soDataSource.getSoStrings(
      context.sessionId,
      soPath,
    );
    final lowerKeyword = keyword.toLowerCase();
    final matched = strings
        .where((value) => value.value.toLowerCase().contains(lowerKeyword))
        .take(100)
        .toList(growable: false);
    if (matched.isEmpty) {
      return '未找到包含关键词 "$keyword" 的字符串';
    }

    final buffer = StringBuffer();
    buffer.writeln('搜索关键词: "$keyword"');
    buffer.writeln('共找到 ${matched.length} 个匹配字符串：\n');
    for (final value in matched) {
      buffer.writeln('"${value.value}"');
      buffer.writeln(
        '  位置: ${value.section}, 偏移: 0x${value.offset.toRadixString(16)}',
      );
      buffer.writeln();
    }
    return buffer.toString();
  }
}

class GenerateSoHookToolHandler extends ApkReverseToolHandlerBase {
  const GenerateSoHookToolHandler(super.context);

  @override
  String get toolName => 'generate_so_hook';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final soPath = call.getString('soPath');
    final symbolName = call.getString('symbolName');
    final address = call.getString('address');
    if (soPath.isEmpty) {
      throw ArgumentError('soPath 不能为空');
    }
    if (symbolName.isEmpty) {
      throw ArgumentError('symbolName 不能为空');
    }
    if (address.isEmpty) {
      throw ArgumentError('address 不能为空');
    }

    // 解析失败抛 FormatException → 执行器映射为 E_PARAM
    final parsedAddress = int.parse(
      address.replaceFirst('0x', ''),
      radix: 16,
    );
    return context.soDataSource.generateFridaHook(
      context.sessionId,
      soPath,
      symbolName,
      parsedAddress,
    );
  }
}

/// 系统库 / 官方框架 / 语言运行时的类名前缀。
///
/// 这类类名几乎不是逆向分析目标，命中关键词时会成片淹没业务类
/// （例如搜索 "serial" 命中大量 java.io.* / androidx.* 类）。
const _noiseClassPrefixes = <String>[
  'java.',
  'javax.',
  'jdk.',
  'sun.',
  'android.',
  'androidx.',
  'dalvik.',
  'libcore.',
  'kotlin.',
  'kotlinx.',
  'org.jetbrains.',
];

bool _isNoiseClassName(String className) {
  final lower = className.toLowerCase();
  for (final prefix in _noiseClassPrefixes) {
    if (lower.startsWith(prefix)) return true;
  }
  return false;
}

/// 类名相关度打分：简单名命中关键词 > 简单名短 > 包层级少。
int _classRelevance(String className, String lowerKeyword) {
  final dotIndex = className.lastIndexOf('.');
  final simpleName = dotIndex >= 0
      ? className.substring(dotIndex + 1)
      : className;
  var score = 0;
  if (simpleName.toLowerCase().contains(lowerKeyword)) score += 1000;
  score += (200 - simpleName.length).clamp(0, 200);
  final depth = '.'.allMatches(className).length;
  score += (50 - depth * 5).clamp(0, 50);
  return score;
}

/// 剥离反编译结果中的 Kotlin `@Metadata(...)` 注解块。
///
/// 该注解内部是 base64/protobuf 风格的编码数据（mv/kv/d1/d2），
/// 单条常达上千字符，对逆向分析没有价值，却会挤占上下文预算。
String _stripKotlinMetadata(String source) {
  final marker = RegExp(r'@+(?:[\w.]+\.)?Metadata\(');
  if (!marker.hasMatch(source)) return source;

  final chunks = <String>[];
  var cursor = 0;
  while (true) {
    final match = marker.firstMatch(source.substring(cursor));
    if (match == null) {
      chunks.add(source.substring(cursor));
      break;
    }
    final start = cursor + match.start;
    chunks.add(source.substring(cursor, start));

    // 从注解的 '(' 开始做括号配平扫描，遇到字符串字面量时跳过。
    var depth = 0;
    var index = cursor + match.end - 1;
    var inString = false;
    var escaped = false;
    for (; index < source.length; index++) {
      final ch = source.codeUnitAt(index);
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (ch == 0x5C) {
          // 反斜杠
          escaped = true;
        } else if (ch == 0x22) {
          // 双引号
          inString = false;
        }
        continue;
      }
      if (ch == 0x22) {
        inString = true;
      } else if (ch == 0x28) {
        // '('
        depth++;
      } else if (ch == 0x29) {
        // ')'
        depth--;
        if (depth == 0) {
          index++;
          break;
        }
      }
    }

    // 注解独占一行时，连同行尾空白与换行一起吞掉，避免留下空行。
    var next = index;
    while (next < source.length &&
        (source[next] == ' ' || source[next] == '\t')) {
      next++;
    }
    final restOfLineBlank =
        next >= source.length || source[next] == '\r' || source[next] == '\n';
    if (restOfLineBlank) {
      chunks[chunks.length - 1] = chunks.last.replaceFirst(
        RegExp(r'[ \t]+$'),
        '',
      );
      if (next < source.length && source[next] == '\r') next++;
      if (next < source.length && source[next] == '\n') next++;
      cursor = next;
    } else {
      cursor = index;
    }
  }
  return chunks.join();
}
