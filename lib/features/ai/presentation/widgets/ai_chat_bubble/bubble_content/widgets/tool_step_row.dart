import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/features/ai/presentation/states/ai_tool_invocation_view.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_compact_scope.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/bubble_content/widgets/tool_result_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 单条工具调用的统一状态图标（16 见方槽位内使用）。
Widget _toolStatusWidget(AiToolInvocationViewStatus status, double scale) {
  switch (status) {
    case AiToolInvocationViewStatus.preparing:
    case AiToolInvocationViewStatus.running:
      return SizedBox(
        width: 12 * scale,
        height: 12 * scale,
        child: CircularProgressIndicator(strokeWidth: 1.6 * scale),
      );
    case AiToolInvocationViewStatus.succeeded:
      return Icon(
        Icons.check_rounded,
        size: 15 * scale,
        color: const Color(0xFF4CAF50),
      );
    case AiToolInvocationViewStatus.failed:
      return Icon(
        Icons.error_outline_rounded,
        size: 15 * scale,
        color: const Color(0xFFF44336),
      );
    case AiToolInvocationViewStatus.awaitingApproval:
      return Icon(
        Icons.hourglass_top_rounded,
        size: 15 * scale,
        color: const Color(0xFFFF9800),
      );
  }
}

/// 工具调用区入口：普通状态渲染为单行步骤，仅 `awaitingApproval` 保留审批卡片。
///
/// 单条直接内联；多条折叠成「已执行 N 个步骤」，默认收起。此组件替代原先
/// 逐条渲染彩色卡片的方式，对齐 Aisupass 的轻量工具反馈。
class ToolInvocationList extends HookWidget {
  const ToolInvocationList({
    super.key,
    required this.invocations,
    this.onRetry,
    this.onApprove,
    this.onReject,
  });

  final List<AiToolInvocationView> invocations;
  final VoidCallback? onRetry;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    if (invocations.isEmpty) {
      return const SizedBox.shrink();
    }
    if (invocations.length == 1) {
      return _buildEntry(context, invocations.first);
    }

    final scale = AiChatCompactScope.scaleOf(context);
    final expanded = useState(false);
    final muted = context.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(6 * scale),
          onTap: () => expanded.value = !expanded.value,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 2 * scale),
            child: Row(
              children: [
                SizedBox(
                  width: 16 * scale,
                  height: 16 * scale,
                  child: Center(child: _buildGroupStatus(scale)),
                ),
                SizedBox(width: 8 * scale),
                Text(
                  context.isZh
                      ? '已执行 ${invocations.length} 个步骤'
                      : 'Executed ${invocations.length} steps',
                  style: TextStyle(
                    fontSize: 12.5 * scale,
                    height: 1.3,
                    color: muted,
                  ),
                ),
                SizedBox(width: 4 * scale),
                Icon(
                  expanded.value ? Icons.expand_less : Icons.expand_more,
                  size: 15 * scale,
                  color: muted.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
        if (expanded.value)
          Padding(
            padding: EdgeInsets.only(left: 8 * scale, top: 2 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < invocations.length; i++) ...[
                  if (i > 0) SizedBox(height: 6 * scale),
                  _buildEntry(context, invocations[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }

  /// 聚合状态：审批 > 进行中 > 失败 > 成功。
  Widget _buildGroupStatus(double scale) {
    final status = invocations.map((e) => e.status).toList(growable: false);
    if (status.contains(AiToolInvocationViewStatus.awaitingApproval)) {
      return _toolStatusWidget(AiToolInvocationViewStatus.awaitingApproval, scale);
    }
    if (status.any(
      (s) =>
          s == AiToolInvocationViewStatus.running ||
          s == AiToolInvocationViewStatus.preparing,
    )) {
      return _toolStatusWidget(AiToolInvocationViewStatus.running, scale);
    }
    if (status.contains(AiToolInvocationViewStatus.failed)) {
      return _toolStatusWidget(AiToolInvocationViewStatus.failed, scale);
    }
    return _toolStatusWidget(AiToolInvocationViewStatus.succeeded, scale);
  }

  Widget _buildEntry(BuildContext context, AiToolInvocationView invocation) {
    if (invocation.status == AiToolInvocationViewStatus.awaitingApproval) {
      return ToolResultCard(
        content: '',
        invocation: invocation,
        onRetry: onRetry,
        onApprove: onApprove,
        onReject: onReject,
      );
    }
    return ToolStepRow(invocation: invocation);
  }
}

/// 单行工具步骤：状态位 + 名称 + 等宽耗时 + 展开箭头，展开后是一段
/// 悬挂在左竖线上的等宽正文（对齐 Aisupass）。
class ToolStepRow extends HookWidget {
  const ToolStepRow({super.key, required this.invocation});

  final AiToolInvocationView invocation;

  static const int _maxBodyLines = 12;

  @override
  Widget build(BuildContext context) {
    final scale = AiChatCompactScope.scaleOf(context);
    final expanded = useState(false);
    final showAll = useState(false);

    final result = invocation.resultContent?.trim() ?? '';
    final body = result.isNotEmpty ? result : invocation.argumentsJson.trim();
    final lines = body.split('\n');
    final bool truncatable = lines.length > _maxBodyLines;
    final bool truncated = truncatable && !showAll.value;
    final int hiddenLines = lines.length - _maxBodyLines;
    final String displayed = truncated ? lines.take(_maxBodyLines).join('\n') : body;

    final muted = context.colorScheme.onSurfaceVariant;
    final duration = invocation.duration;

    return Padding(
      padding: EdgeInsets.only(left: 8 * scale, bottom: 4 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(6 * scale),
            onTap: body.isEmpty
                ? null
                : () => expanded.value = !expanded.value,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2 * scale),
              child: Row(
                children: [
                  SizedBox(
                    width: 16 * scale,
                    height: 16 * scale,
                    child: Center(
                      child: _toolStatusWidget(invocation.status, scale),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Expanded(
                    child: Text(
                      invocation.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5 * scale,
                        height: 1.3,
                        color: muted,
                      ),
                    ),
                  ),
                  if (duration != null) ...[
                    SizedBox(width: 8 * scale),
                    Text(
                      '${duration.inMilliseconds}ms',
                      style: TextStyle(
                        fontSize: 10.5 * scale,
                        fontFamily: 'monospace',
                        color: muted.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  if (body.isNotEmpty) ...[
                    SizedBox(width: 4 * scale),
                    Icon(
                      expanded.value ? Icons.expand_less : Icons.expand_more,
                      size: 15 * scale,
                      color: muted.withValues(alpha: 0.6),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (expanded.value && body.isNotEmpty)
            Container(
              margin: EdgeInsets.only(left: 8 * scale, top: 2 * scale),
              padding: EdgeInsets.fromLTRB(10 * scale, 2 * scale, 0, 2 * scale),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: context.colorScheme.outlineVariant.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayed,
                    style: TextStyle(
                      fontSize: 11.5 * scale,
                      height: 1.5,
                      fontFamily: 'monospace',
                      color: muted.withValues(alpha: 0.9),
                    ),
                  ),
                  if (truncated)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAll.value = true,
                      child: Padding(
                        padding: EdgeInsets.only(top: 4 * scale),
                        child: Text(
                          context.isZh
                              ? '… 更多 $hiddenLines 行'
                              : '… $hiddenLines more lines',
                          style: TextStyle(
                            fontSize: 11 * scale,
                            color: context.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
