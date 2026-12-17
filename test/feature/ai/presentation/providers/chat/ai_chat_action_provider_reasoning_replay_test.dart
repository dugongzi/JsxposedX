import 'dart:convert';

import 'package:JsxposedX/features/ai/data/models/ai_message_record_dto.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_system_models.dart';
import 'package:JsxposedX/features/ai/presentation/mappers/ai_chat_view_message_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('replays persisted reasoning and answer without duplicating either', () {
    final message = AiMessage(
      id: 'assistant-replay',
      conversationId: 'conversation',
      role: AiMessageRole.assistant,
      parts: const [
        AiContentPart.reasoning('Inspect the class before answering.'),
        AiContentPart.text('The result is ready.'),
      ],
      createdAt: DateTime.utc(2026, 12, 17),
    );
    final restored = AiMessageRecordDto.fromJson(
      jsonDecode(jsonEncode(AiMessageRecordDto.fromEntity(message).toJson()))
          as Map<String, dynamic>,
    ).toEntity();
    const mapper = AiChatViewMessageMapper();
    final initial = mapper.mapHistory([message]).single;
    final replay = mapper.mapHistory([restored]).single;

    expect(replay.id, initial.id);
    expect(replay.content, initial.content);
    expect(
      'Inspect the class before answering.'.allMatches(replay.content),
      hasLength(1),
    );
    expect('The result is ready.'.allMatches(replay.content), hasLength(1));
    expect(replay.isError, isFalse);
  });
}
