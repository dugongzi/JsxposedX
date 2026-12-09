import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_compact_scope.dart';
import 'package:material_ui/material_ui.dart';

import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_content/bubble_content.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_states/bubble_state.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_toolbar/bubble_toolbar.dart';

abstract class BaseBubbleContainerPart {
  const BaseBubbleContainerPart();

  Widget build(
    BuildContext context,
    BubbleState state, {
    required BaseBubbleContentPart contentPart,
    required BaseBubbleToolbarPart toolbarPart,
  }) {
    final isCompact = AiChatCompactScope.of(context);
    final scopeScale = AiChatCompactScope.scaleOf(context);
    final bubbleChild = contentPart.build(
      context,
      state,
      toolbarPart: toolbarPart,
    );

    return Row(
      mainAxisAlignment: resolveMainAxisAlignment(state),
      crossAxisAlignment: resolveCrossAxisAlignment(state),
      children: [
        ...buildLeadingWidgets(context, state),
        Flexible(
          child: Align(
            alignment: resolveBubbleAlignment(state),
            child: Container(
              margin: resolveBubbleMargin(
                state,
                isCompact: isCompact,
                scale: scopeScale,
              ),
              padding: resolveBubblePadding(
                state,
                isCompact: isCompact,
                scale: scopeScale,
              ),
              constraints: resolveBubbleConstraints(
                context,
                state,
                isCompact: isCompact,
                scale: scopeScale,
              ),
              decoration: buildBubbleDecoration(
                context,
                state,
                isCompact: isCompact,
                scale: scopeScale,
              ),
              child: bubbleChild,
            ),
          ),
        ),
        ...buildTrailingWidgets(context, state),
      ],
    );
  }

  @protected
  MainAxisAlignment resolveMainAxisAlignment(BubbleState state) {
    if (state.isSystem) {
      return MainAxisAlignment.center;
    }
    return state.isUser ? MainAxisAlignment.end : MainAxisAlignment.start;
  }

  @protected
  CrossAxisAlignment resolveCrossAxisAlignment(BubbleState state) {
    if (state.isSystem) {
      return CrossAxisAlignment.center;
    }
    return CrossAxisAlignment.end;
  }

  @protected
  Alignment resolveBubbleAlignment(BubbleState state) {
    if (state.isSystem) {
      return Alignment.center;
    }
    return state.isUser ? Alignment.centerRight : Alignment.centerLeft;
  }

  @protected
  EdgeInsetsGeometry resolveBubbleMargin(
    BubbleState state, {
    required bool isCompact,
    required double scale,
  }) {
    if (state.isSystem) {
      return EdgeInsets.symmetric(
        vertical: (isCompact ? 6 : 8) * scale,
        horizontal: (isCompact ? 12 : 16) * scale,
      );
    }
    return EdgeInsets.only(bottom: (isCompact ? 12 : 16) * scale);
  }

  @protected
  EdgeInsetsGeometry resolveBubblePadding(
    BubbleState state, {
    required bool isCompact,
    required double scale,
  }) {
    if (state.isSystem) {
      return EdgeInsets.symmetric(
        horizontal: (isCompact ? 10 : 12) * scale,
        vertical: (isCompact ? 4 : 5) * scale,
      );
    }
    return EdgeInsets.symmetric(
      horizontal: state.isToolResult
          ? 0
          : ((isCompact ? 12 : 14) * scale),
      vertical: state.isToolResult ? 0 : ((isCompact ? 9 : 10) * scale),
    );
  }

  @protected
  BoxConstraints resolveBubbleConstraints(
    BuildContext context,
    BubbleState state, {
    required bool isCompact,
    required double scale,
  }) {

    final bool hasCode = state.content.contains('```');
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double ratio = hasCode ? 0.92 : 0.78;
    // 桌面/平板通栏：不再区分是否带代码块，统一上限 860（对齐 Aisupass）。
    // 紧凑态（悬浮窗/分屏）仍按屏宽比例收敛，避免撑破小窗。
    final double cap = 860.0 * scale;
    final double width = isCompact ? screenWidth * ratio : cap;
    return BoxConstraints(maxWidth: width < cap ? width : cap);
  }

  @protected
  Decoration? buildBubbleDecoration(
    BuildContext context,
    BubbleState state, {
    required bool isCompact,
    required double scale,
  }) {
    if (state.isToolResult) {
      return null;
    }

    // 系统提示（如上下文压缩、角色设定回执）：居中胶囊样式，
    // 弱化背景与字体，与用户/AI 对话气泡明确区分。
    if (state.isSystem) {
      return BoxDecoration(
        color: context.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999 * scale),
      );
    }


    // 助手侧：无底色、无描边、无圆角的通栏正文（对齐 Aisupass），
    // 仅错误态保留淡红底以便辨识，避免与工具栏/引用块视觉打架。
    // 用户侧同样不画气泡：依靠右对齐 + 角色工具栏区分，不再套底色与描边。
    if (state.isError) {
      return BoxDecoration(
        color: context.colorScheme.errorContainer.withValues(alpha: 0.5),
      );
    }
    return null;
  }

  @protected
  List<Widget> buildLeadingWidgets(BuildContext context, BubbleState state) {
    if (!state.isUser && state.isError) {
      return [buildRetryAction(context, state, isLeading: true)];
    }
    return const [];
  }

  @protected
  List<Widget> buildTrailingWidgets(BuildContext context, BubbleState state) {
    if (state.isUser && state.isError) {
      return [buildRetryAction(context, state, isLeading: false)];
    }
    return const [];
  }

  @protected
  Widget buildRetryAction(
    BuildContext context,
    BubbleState state, {
    required bool isLeading,
  }) {
    final scale = AiChatCompactScope.scaleOf(context);
    return GestureDetector(
      onTap: state.onRetry,
      child: Padding(
        padding: EdgeInsets.only(
          right: isLeading ? 8 * scale : 0,
          left: isLeading ? 0 : 8 * scale,
          bottom: 20 * scale,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 8 * scale,
            vertical: 6 * scale,
          ),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999 * scale),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.refresh_rounded,
                color: Colors.redAccent,
                size: 14 * scale,
              ),
              SizedBox(width: 4 * scale),
              Text(
                state.retryLabel ?? context.l10n.retry,
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 11 * scale,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DefaultBubbleContainerPart extends BaseBubbleContainerPart {
  const DefaultBubbleContainerPart();
}
