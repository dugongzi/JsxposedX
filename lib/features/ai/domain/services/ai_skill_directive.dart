import 'package:JsxposedX/features/ai/domain/models/ai_system_models.dart';
import 'package:JsxposedX/features/ai/domain/services/ai_multimodal_message_codec.dart';

/// 用户手动指定技能的请求侧翻译。
///
/// 技能以结构化字段 [AiMessage.skills] 存储与展示，正文只保留用户原文；
/// 只有在组装发给模型的请求时，才由这里把技能翻译成加载指令（与模型厂商
/// 无关，任何支持工具调用的模型都可用），且结果不回写持久化消息。
class AiSkillDirective {
  AiSkillDirective._();

  /// 加载技能的指令文本。
  static String instruction(List<String> skills) =>
      '[User-selected skills: ${skills.join(', ')}]\n'
      'Before responding, call the read_skill tool to load each skill listed '
      'above, then follow their instructions to handle the request below.';

  /// 为带技能的用户消息生成请求用副本；其余消息原样返回。
  ///
  /// 指令必须写进正文本身而不是追加独立的文本 part：各协议适配器会先把
  /// 全部文本 part 拼接后再判断是否为多模态编码消息，多出的 part 会破坏
  /// 编码前缀，导致图片/文件附件无法识别。
  static AiMessage apply(AiMessage message) {
    if (message.role != AiMessageRole.user || message.skills.isEmpty) {
      return message;
    }
    final directive = instruction(message.skills);
    final text = message.parts
        .whereType<AiTextPart>()
        .map((part) => part.text)
        .join();
    final parsed = AiMultimodalMessageCodec.isEncoded(text)
        ? AiMultimodalMessageCodec.parse(text)
        : null;
    final nextText = parsed != null
        ? AiMultimodalMessageCodec.replaceUserText(
            text,
            '$directive\n\n${parsed.text}',
          )
        : '$directive\n\n$text';
    return message.copyWith(
      parts: [
        AiContentPart.text(nextText),
        ...message.parts.where((part) => part is! AiTextPart),
      ],
    );
  }
}
