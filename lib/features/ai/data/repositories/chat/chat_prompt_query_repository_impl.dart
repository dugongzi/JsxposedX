import 'package:JsxposedX/features/ai/data/datasources/chat/chat_prompt_query_datasource.dart';
import 'package:JsxposedX/features/ai/data/models/chat_prompt_dto.dart';
import 'package:JsxposedX/features/ai/domain/models/chat_prompt.dart';
import 'package:JsxposedX/features/ai/domain/repositories/chat/chat_prompt_query_repository.dart';

/// 常用提示词只读仓储实现：DTO → Entity 的唯一转换点。
class ChatPromptQueryRepositoryImpl implements ChatPromptQueryRepository {
  const ChatPromptQueryRepositoryImpl({
    required ChatPromptQueryDatasource datasource,
  }) : _datasource = datasource;

  final ChatPromptQueryDatasource _datasource;

  @override
  Future<List<ChatPrompt>> loadAll() async {
    final List<ChatPromptDto> prompts = await _datasource.loadAll();
    return prompts
        .map((ChatPromptDto item) => item.toEntity())
        .toList(growable: false);
  }
}
