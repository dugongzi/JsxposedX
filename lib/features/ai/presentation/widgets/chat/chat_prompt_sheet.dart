import 'dart:io';

import 'package:JsxposedX/common/pages/toast.dart';
import 'package:JsxposedX/common/widgets/custom_text_field.dart';
import 'package:JsxposedX/common/widgets/overlay_window/overlay_panel_dialog.dart';
import 'package:JsxposedX/common/widgets/overlay_window/overlay_text_input_context_menu.dart';
import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/features/ai/domain/models/chat_prompt.dart';
import 'package:JsxposedX/features/ai/presentation/providers/chat/chat_prompt_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 当前是否桌面平台（桌面下用固定尺寸，不跟随屏幕缩放）。
bool get _isDesktop =>
    !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

/// 打开常用提示词弹层；选中后由调用方插入输入框。
Future<void> showChatPromptSheet(
  BuildContext context, {
  required ValueChanged<ChatPrompt> onPick,
}) {
  final bool isDesktop = _isDesktop;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final double radius = isDesktop ? 16 : 22.r;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 560 : double.infinity,
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
            ),
            child: Material(
              color: sheetContext.colorScheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
              clipBehavior: Clip.antiAlias,
              child: ChatPromptPicker(onPick: onPick),
            ),
          ),
        ),
      );
    },
  );
}

/// 提示词选择器内容体。
///
/// 默认以底部弹层使用；悬浮窗把 [embedded] 置为 true 后塞进覆盖层面板，
/// 此时标题由面板提供，这里只保留新建入口，编辑与删除确认也改由
/// 覆盖层面板承载（悬浮窗内 showDialog 不可用）。
class ChatPromptPicker extends HookConsumerWidget {
  const ChatPromptPicker({
    super.key,
    required this.onPick,
    this.embedded = false,
  });

  final ValueChanged<ChatPrompt> onPick;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final ChatPromptsState state = ref.watch(chatPromptsProvider);
    final ChatPrompts actions = ref.read(chatPromptsProvider.notifier);

    Future<void> openEditor({ChatPrompt? prompt}) async {
      final String title = prompt == null
          ? l10n.chatPromptAdd
          : l10n.chatPromptEdit;
      final _PromptDraft? draft = embedded
          ? await _showOverlayForm<_PromptDraft>(
              context: context,
              title: title,
              builder:
                  (BuildContext _, ValueChanged<_PromptDraft?> close) =>
                      _PromptEditorForm(
                        prompt: prompt,
                        useOverlayField: true,
                        onCancel: () => close(null),
                        onSubmit: close,
                      ),
            )
          : await showDialog<_PromptDraft>(
              context: context,
              builder: (BuildContext _) => _PromptEditorDialog(prompt: prompt),
            );
      if (draft == null) return;
      await actions.save(
        id: prompt?.id,
        title: draft.title,
        content: draft.content,
      );
      if (!context.mounted) return;
      ToastMessage.show(l10n.chatPromptSaved);
    }

    Future<void> confirmDelete(ChatPrompt prompt) async {
      final String message = l10n.chatPromptDeleteConfirm(prompt.displayTitle);
      final bool? confirmed = embedded
          ? await _showOverlayForm<bool>(
              context: context,
              title: l10n.chatPromptDelete,
              builder: (BuildContext _, ValueChanged<bool?> close) =>
                  _ConfirmPanel(
                    message: message,
                    onCancel: () => close(false),
                    onConfirm: () => close(true),
                  ),
            )
          : await showDialog<bool>(
              context: context,
              builder: (BuildContext dialogContext) => AlertDialog(
                title: Text(dialogContext.l10n.chatPromptDelete),
                content: Text(message),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(dialogContext.l10n.aiCancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: dialogContext.colorScheme.error,
                      foregroundColor: dialogContext.colorScheme.onError,
                    ),
                    child: Text(dialogContext.l10n.delete),
                  ),
                ],
              ),
            );
      if (confirmed != true) return;
      await actions.remove(prompt.id);
      if (!context.mounted) return;
      ToastMessage.show(l10n.chatPromptDeleted);
    }

    /// 关闭当前承载层（底部弹层或覆盖层面板）后把提示词交给调用方。
    void insert(ChatPrompt prompt) {
      Navigator.of(context).pop();
      onPick(prompt);
    }

    // 悬浮窗里标题由覆盖层面板绘制，这里只补一个新建入口。
    final Widget listBody = state.prompts.isEmpty
        ? Padding(
            padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
            child: Text(
              state.loaded ? l10n.chatPromptEmpty : l10n.chatPromptLoading,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        : ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(10.w, 2.h, 10.w, 16.h),
            itemCount: state.prompts.length,
            itemBuilder: (BuildContext context, int index) {
              final ChatPrompt prompt = state.prompts[index];
              return _PromptTile(
                prompt: prompt,
                onInsert: () => insert(prompt),
                onEdit: () => openEditor(prompt: prompt),
                onDelete: () => confirmDelete(prompt),
              );
            },
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (embedded)
          Padding(
            padding: EdgeInsets.only(bottom: 4.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => openEditor(),
                icon: Icon(Icons.add_rounded, size: 18.sp),
                label: Text(l10n.chatPromptAdd),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  textStyle: TextStyle(fontSize: 12.sp),
                ),
              ),
            ),
          )
        else ...[
          SizedBox(height: 8.h),
          Container(
            width: 36.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 8.w, 4.h),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.chatPromptTitle,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => openEditor(),
                  tooltip: l10n.chatPromptAdd,
                  icon: Icon(Icons.add_rounded, size: 21.sp),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, size: 20.sp),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
        // 覆盖层面板把内容放进 SingleChildScrollView（高度无界），
        // 不能用 Flexible，改用固定上限的 ConstrainedBox。
        if (embedded)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: listBody,
          )
        else
          Flexible(child: listBody),
      ],
    );
  }
}

/// 单条提示词：点击插入，右侧菜单处理编辑与删除。
class _PromptTile extends HookWidget {
  const _PromptTile({
    required this.prompt,
    required this.onInsert,
    required this.onEdit,
    required this.onDelete,
  });

  final ChatPrompt prompt;
  final VoidCallback onInsert;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDesktop = _isDesktop;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onInsert,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10.w, 9.h, 2.w, 9.h),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      prompt.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isDesktop ? 13.5 : 13.5.sp,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      prompt.content.replaceAll(RegExp(r'\s+'), ' '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isDesktop ? 11.5 : 11.5.sp,
                        height: 1.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onInsert,
                tooltip: l10n.chatPromptInsert,
                icon: Icon(
                  Icons.keyboard_return_rounded,
                  size: 18.sp,
                  color: scheme.primary,
                ),
                visualDensity: VisualDensity.compact,
              ),
              PopupMenuButton<String>(
                tooltip: '',
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 18.sp,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (String value) =>
                    value == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text(context.l10n.chatPromptEdit),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(context.l10n.chatPromptDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 编辑器返回值。
class _PromptDraft {
  const _PromptDraft({required this.title, required this.content});

  final String title;
  final String content;
}

/// 悬浮窗里用覆盖层面板承载表单与确认框（悬浮窗内 showDialog 不可用）。
Future<T?> _showOverlayForm<T>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context, ValueChanged<T?> close) builder,
}) async {
  T? result;
  await showOverlayPanelSheet(
    context: context,
    title: title,
    child: Builder(
      builder: (BuildContext innerContext) => builder(innerContext, (
        T? value,
      ) {
        result = value;
        Navigator.of(innerContext).maybePop();
      }),
    ),
  );
  return result;
}

/// 标题 + 正文表单，宿主弹窗与覆盖层面板共用。
class _PromptEditorForm extends HookWidget {
  const _PromptEditorForm({
    this.prompt,
    required this.onCancel,
    required this.onSubmit,
    this.useOverlayField = false,
  });

  final ChatPrompt? prompt;
  final VoidCallback onCancel;
  final ValueChanged<_PromptDraft> onSubmit;

  /// 悬浮窗需要带自定义文本菜单的输入框，否则长按没有粘贴菜单。
  final bool useOverlayField;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final TextEditingController titleController = useTextEditingController(
      text: prompt?.title ?? '',
    );
    final TextEditingController contentController = useTextEditingController(
      text: prompt?.content ?? '',
    );
    final ValueNotifier<String?> error = useState<String?>(null);

    void submit() {
      final String content = contentController.text.trim();
      if (content.isEmpty) {
        error.value = l10n.chatPromptContentRequired;
        return;
      }
      onSubmit(
        _PromptDraft(title: titleController.text.trim(), content: content),
      );
    }

    Widget overlayField({
      required TextEditingController controller,
      required String label,
      required String hint,
      required int maxLines,
      required bool multiline,
    }) {
      return CustomTextField(
        controller: controller,
        labelText: label,
        hintText: hint,
        maxLines: maxLines,
        keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
        contextMenuBuilder: buildOverlayTextInputContextMenu,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.22),
        focusedBorderColor: scheme.primary,
        enabledBorderColor: scheme.outlineVariant.withValues(alpha: 0.34),
        onChanged: multiline
            ? (String? _) {
                if (error.value != null) error.value = null;
              }
            : null,
      );
    }

    Widget plainField({
      required TextEditingController controller,
      required String label,
      required String hint,
      required int maxLines,
      required bool multiline,
    }) {
      return TextField(
        controller: controller,
        minLines: multiline ? 3 : 1,
        maxLines: maxLines,
        textInputAction: multiline
            ? TextInputAction.newline
            : TextInputAction.next,
        decoration: InputDecoration(labelText: label, hintText: hint),
        onChanged: multiline
            ? (String _) {
                if (error.value != null) error.value = null;
              }
            : null,
      );
    }

    final Widget Function({
      required TextEditingController controller,
      required String label,
      required String hint,
      required int maxLines,
      required bool multiline,
    })
    field = useOverlayField ? overlayField : plainField;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        field(
          controller: titleController,
          label: l10n.chatPromptName,
          hint: l10n.chatPromptNameHint,
          maxLines: 1,
          multiline: false,
        ),
        const SizedBox(height: 12),
        field(
          controller: contentController,
          label: l10n.chatPromptContent,
          hint: l10n.chatPromptContentHint,
          maxLines: 6,
          multiline: true,
        ),
        if (error.value != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            error.value!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                child: Text(l10n.aiCancel),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(onPressed: submit, child: Text(l10n.save)),
            ),
          ],
        ),
      ],
    );
  }
}

/// 宿主页面的编辑弹窗。
class _PromptEditorDialog extends StatelessWidget {
  const _PromptEditorDialog({this.prompt});

  final ChatPrompt? prompt;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(
        prompt == null ? context.l10n.chatPromptAdd : context.l10n.chatPromptEdit,
      ),
      content: SizedBox(
        width: 420,
        child: _PromptEditorForm(
          prompt: prompt,
          onCancel: () => Navigator.of(context).pop(),
          onSubmit: (_PromptDraft draft) => Navigator.of(context).pop(draft),
        ),
      ),
    );
  }
}

/// 覆盖层面板里的删除确认。
class _ConfirmPanel extends StatelessWidget {
  const _ConfirmPanel({
    required this.message,
    required this.onCancel,
    required this.onConfirm,
  });

  final String message;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(message, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                child: Text(l10n.aiCancel),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: onConfirm,
                style: FilledButton.styleFrom(
                  backgroundColor: context.colorScheme.error,
                  foregroundColor: context.colorScheme.onError,
                ),
                child: Text(l10n.delete),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
