import 'package:JsxposedX/common/widgets/app_code_editor/app_code_editor.dart';
import 'package:JsxposedX/features/ai/domain/services/ai_question_parser.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_list_card.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_method_card.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_permission_card.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_question_card.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_steps_card.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_markdown/zuraffa_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:re_editor/re_editor.dart';

import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_states/bubble_state.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_toolbar/bubble_toolbar.dart';
class AiCodeElementBuilder extends MarkdownElementBuilder {
  final BubbleState state;
  final BaseBubbleToolbarPart toolbarPart;
  final double? initialFontSize;
  final double uiScale;
  final bool isCompact;

  AiCodeElementBuilder({
    required this.state,
    required this.toolbarPart,
    this.initialFontSize,
    this.uiScale = 1.0,
    this.isCompact = false,
  });

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final rawLanguage =
        element.attributes['class']?.replaceFirst('language-', '') ?? '';
    final codeContent = element.textContent.trim();

    // 解析增强 Markdown 语法：javascript:xposed:fileName 或 javascript:frida:fileName
    String language = rawLanguage;
    String? scriptType;
    String? suggestedFileName;
    
    if (rawLanguage.startsWith('javascript:')) {
      final parts = rawLanguage.split(':');
      if (parts.length >= 3) {
        language = parts[0]; // javascript
        scriptType = parts[1]; // xposed 或 frida
        suggestedFileName = parts.sublist(2).join(':'); // 文件名（可能包含冒号）
      } else if (parts.length == 2) {
        language = parts[0]; // javascript
        scriptType = parts[1]; // xposed 或 frida
      }
    }

    if (!element.textContent.contains('\n') && language.isEmpty) {
      return null;
    }

    if (language == 'list') {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
        child: AiListCard(rawContent: codeContent),
      );
    }

    if (language == 'method') {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
        child: AiMethodCard(rawContent: codeContent),
      );
    }

    if (language == 'steps') {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
        child: AiStepsCard(rawContent: codeContent),
      );
    }

    if (language == 'permissions') {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
        child: AiPermissionCard(rawContent: codeContent),
      );
    }

    if (language == 'question') {
      // Markdown 元素构建器拿到的只是代码块内部文本，不含 ``` 围栏。
      final question = AiQuestionParser.parseBlockBody(element.textContent);
      if (question == null) return null;
      // 仅当该问题正是当前挂起等待作答的问题时，卡片才可交互；
      // 历史消息里的提问块退化为只读展示。
      final onSubmit = state.pendingQuestion == question
          ? state.onAnswer
          : null;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
        child: AiQuestionCard(question: question, onSubmit: onSubmit),
      );
    }

    final extraActions = toolbarPart.buildCodeActions(
      state: state,
      language: language,
      code: codeContent,
      scriptType: scriptType,
      suggestedFileName: suggestedFileName,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4 * uiScale),
      child: _ChatCodeBlock(
        code: codeContent,
        language: language,
        fontSize: (initialFontSize ?? 12) * uiScale,
        // 对齐 Aisupass 聊天代码块：正文 12、移动端最高 320、桌面 380。
        maxHeight: (isCompact ? 320 : 380) * uiScale,
        extraActions: extraActions,
      ),
    );
  }
}

/// 聊天气泡里的只读代码块。
///
/// 每个代码块独占一个 [CodeLineEditingController]：re_editor 的控制器不能同时
/// 挂在多个 CodeEditor 上——新编辑器 initState 接管 delegate 时会同步通知
/// 旧编辑器，旧编辑器在 build 期间 setState，触发
/// 「setState() or markNeedsBuild() called during build」。
/// 解析成本由 [_CodeLinesCache] 承担，这里只基于缓存的行数据创建控制器。
class _ChatCodeBlock extends HookWidget {
  const _ChatCodeBlock({
    required this.code,
    required this.language,
    required this.fontSize,
    required this.maxHeight,
    required this.extraActions,
  });

  final String code;
  final String language;
  final double fontSize;
  final double maxHeight;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(
      () => CodeLineEditingController(
        codeLines: CodeLines.from(_CodeLinesCache.obtain(code)),
      ),
      [code],
    );
    useEffect(
      () => () {
        // 延后到帧末释放：内容变化时子级 CodeEditor 会在本帧 didUpdateWidget
        // 中从旧控制器 removeListener，立即 dispose 会抛「used after disposed」。
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.dispose(),
        );
      },
      [controller],
    );
    return AppCodeEditor(
      controller: controller,
      language: language,
      readOnly: true,
      initialFontSize: fontSize,
      readOnlyMaxHeight: maxHeight,
      extraActions: extraActions,
    );
  }
}

/// 代码块解析结果缓存。
///
/// 流式输出期间 Markdown 数据每 24ms 变化一次，`MarkdownWidget` 会重新解析
/// 整条消息并逐个调用 [AiCodeElementBuilder.visitElementAfter]；若每次都
/// 从文本重新解析 `CodeLines`，长会话里所有历史代码块都会被逐帧重解析，
/// 这是聊天卡顿的直接来源之一。
///
/// 因此按代码内容做 LRU 缓存。注意缓存的是行数据而非控制器：控制器不可在
/// 多个编辑器间共享（见 [_ChatCodeBlock]），行数据经 [CodeLines.from] 复制后
/// 各自使用。
class _CodeLinesCache {
  _CodeLinesCache._();

  /// 最多缓存的代码块数量。屏幕上同时可见的代码块通常远少于该值。
  static const int maxEntries = 8;

  static final Map<String, CodeLines> _entries = <String, CodeLines>{};

  static CodeLines obtain(String content) {
    final cached = _entries.remove(content);
    if (cached != null) {
      // 命中后重新插入，用 Map 的插入序维持「最近使用在末尾」的 LRU 语义。
      _entries[content] = cached;
      return cached;
    }

    final lines = CodeLines.fromText(content);
    _entries[content] = lines;
    if (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    return lines;
  }
}
