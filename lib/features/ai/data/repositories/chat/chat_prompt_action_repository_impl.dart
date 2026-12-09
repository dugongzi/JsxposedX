import 'package:JsxposedX/features/ai/data/datasources/chat/chat_prompt_action_datasource.dart';
import 'package:JsxposedX/features/ai/data/models/chat_prompt_dto.dart';
import 'package:JsxposedX/features/ai/domain/models/chat_prompt.dart';
import 'package:JsxposedX/features/ai/domain/repositories/chat/chat_prompt_action_repository.dart';

/// 常用提示词写仓储实现：Entity → DTO 的唯一转换点。
class ChatPromptActionRepositoryImpl implements ChatPromptActionRepository {
  const ChatPromptActionRepositoryImpl({
    required ChatPromptActionDatasource datasource,
  }) : _datasource = datasource;

  final ChatPromptActionDatasource _datasource;

  @override
  Future<void> writeAll(List<ChatPrompt> prompts) => _datasource.writeAll(
    prompts.map(ChatPromptDto.fromEntity).toList(growable: false),
  );
}
