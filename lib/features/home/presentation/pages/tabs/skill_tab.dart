import 'package:JsxposedX/common/pages/toast.dart';
import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/core/utils/file_picker_util.dart';
import 'package:JsxposedX/features/skill/data/skill_storage_service.dart';
import 'package:JsxposedX/features/skill/presentation/providers/skill_providers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Skill Tab：管理本地 SKILL.md 技能包，支持 ZIP 导入导出
class SkillTab extends ConsumerWidget {
  const SkillTab({super.key});

  static bool _busy = false;

  /// 供首页 AppBar 调用
  static Future<void> importSkill(BuildContext context, WidgetRef ref) async {
    if (_busy) return;
    _busy = true;
    final l10n = context.l10n;
    try {
      final picked = await FilePickerUtil.pickFile(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (picked == null || !context.mounted) return;

      final service = ref.read(skillStorageServiceProvider);
      final pendings = await _withProgress(
        context,
        () => service.parseZip(picked.bytes),
      );

      final toInstall = <PendingSkillImport>[];
      for (final pending in pendings) {
        if (await service.exists(pending.name)) {
          if (!context.mounted) return;
          final ok = await _confirm(
            context,
            l10n.skillOverwriteConfirm(pending.name),
          );
          if (!ok) continue;
        }
        toInstall.add(pending);
      }
      if (toInstall.isEmpty || !context.mounted) return;

      final installed = <String>[];
      final failed = <String>[];
      await _withProgress(context, () async {
        for (final pending in toInstall) {
          try {
            await service.install(pending);
            installed.add(pending.name);
          } catch (e) {
            failed.add('${pending.name}: $e');
          }
        }
      });
      ref.invalidate(skillListProvider);
      if (installed.isNotEmpty) {
        ToastMessage.show(l10n.skillImportSuccess(installed.join(', ')));
      }
      if (failed.isNotEmpty) {
        ToastMessage.show(l10n.skillImportFailed(failed.join('\n')));
      }
    } catch (e) {
      ToastMessage.show(l10n.skillImportFailed('$e'));
    } finally {
      _busy = false;
    }
  }

  /// 显示不可取消的加载框执行耗时任务
  static Future<T> _withProgress<T>(
    BuildContext context,
    Future<T> Function() task,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    try {
      return await task();
    } finally {
      navigator.pop();
    }
  }

  static Future<bool> _confirm(BuildContext context, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(skillListProvider);

    return skills.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.extension_outlined,
                  size: 48.sp,
                  color: context.colorScheme.onSurfaceVariant,
                ),
                SizedBox(height: 12.h),
                Text(context.l10n.skillEmpty,
                    style: context.textTheme.titleMedium),
                SizedBox(height: 6.h),
                Text(
                  context.l10n.skillEmptyHint,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 16.h),
                FilledButton.icon(
                  onPressed: () => importSkill(context, ref),
                  icon: const Icon(Icons.file_download_outlined),
                  label: Text(context.l10n.skillImport),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.refresh(skillListProvider.future),
          child: ListView.separated(
            padding: EdgeInsets.only(bottom: 100.h),
            itemCount: list.length,
            separatorBuilder: (_, _) => SizedBox(height: 8.h),
            itemBuilder: (context, index) =>
                _SkillCard(skill: list[index], onConfirm: _confirm),
          ),
        );
      },
    );
  }
}

class _SkillCard extends ConsumerWidget {
  const _SkillCard({required this.skill, required this.onConfirm});

  final SkillInfo skill;
  final Future<bool> Function(BuildContext, String) onConfirm;

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    try {
      final bytes = await SkillTab._withProgress(
        context,
        () => ref.read(skillStorageServiceProvider).exportZip(skill),
      );
      final path = await FilePicker.platform.saveFile(
        dialogTitle: l10n.skillExport,
        fileName: '${skill.name}.zip',
        type: FileType.custom,
        allowedExtensions: ['zip'],
        bytes: bytes,
      );
      if (path == null) return;
      ToastMessage.show(l10n.skillExportSuccess);
    } catch (e) {
      ToastMessage.show(l10n.skillExportFailed('$e'));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await onConfirm(
      context,
      context.l10n.skillDeleteConfirm(skill.name),
    );
    if (!ok) return;
    await ref.read(skillStorageServiceProvider).delete(skill);
    ref.invalidate(skillListProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.extension, color: context.colorScheme.primary),
        title: Text(skill.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: skill.description.isEmpty
            ? null
            : Text(
                skill.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => value == 'export'
              ? _export(context, ref)
              : _delete(context, ref),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'export',
              child: Text(context.l10n.skillExport),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text(context.l10n.skillDelete),
            ),
          ],
        ),
      ),
    );
  }
}
