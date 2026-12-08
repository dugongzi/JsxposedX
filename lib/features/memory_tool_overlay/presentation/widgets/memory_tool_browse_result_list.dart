import 'package:JsxposedX/common/pages/toast.dart';
import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/models/memory_tool_display_item.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_action_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_breakpoint_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_query_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_tool_browse_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_tool_instruction_history_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/providers/memory_tool_saved_items_provider.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/utils/memory_tool_pointer_utils.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/utils/memory_tool_search_result_presenter.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_breakpoint_config_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_copy_value_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_debug_instruction_editor_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_offset_preview_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_pointer_scan_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_search_result_action_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_search_result_dialog.dart';
import 'package:JsxposedX/features/memory_tool_overlay/presentation/widgets/memory_tool_search_result_tile.dart';
import 'package:JsxposedX/features/overlay_window/presentation/providers/overlay_window_host_runtime_provider.dart';
import 'package:JsxposedX/generated/memory_tool.g.dart'
    show
        MemoryInstructionPatchRequest,
        MemoryValuePreview,
        PointerScanRequest;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class MemoryToolBrowseResultList extends HookConsumerWidget {
  const MemoryToolBrowseResultList({
    super.key,
    required this.listStorageKey,
    required this.focusRequestId,
    required this.scrollController,
    required this.results,
    required this.anchorAddress,
    required this.isSelected,
    required this.onToggleSelection,
    required this.livePreviewsAsync,
    required this.previousValueByAddress,
    this.processPid,
    this.initialFrozenStateByAddress = const <int, bool>{},
    this.onNavigateToAddress,
    this.onJumpToPointer,
    this.onStartAutoChase,
    this.onStartPointerScan,
    this.onOpenDebugTab,
  });

  final PageStorageKey<String> listStorageKey;
  final int focusRequestId;
  final ScrollController scrollController;
  final List<MemoryToolDisplayItem> results;
  final int? anchorAddress;
  final bool Function(int address) isSelected;
  final void Function(MemoryToolDisplayItem result) onToggleSelection;
  final AsyncValue<Map<int, MemoryValuePreview>> livePreviewsAsync;
  final Map<int, String> previousValueByAddress;
  final int? processPid;
  final Map<int, bool> initialFrozenStateByAddress;
  final Future<void> Function(
    MemoryToolDisplayItem result,
    MemoryValuePreview? preview,
    String displayValue,
    int targetAddress,
  )?
  onNavigateToAddress;
  final Future<void> Function(
    MemoryToolDisplayItem result,
    MemoryValuePreview? preview,
    String displayValue,
  )?
  onJumpToPointer;
  final Future<void> Function(PointerScanRequest request, int maxDepth)?
  onStartAutoChase;
  final Future<void> Function(PointerScanRequest request)? onStartPointerScan;
  final VoidCallback? onOpenDebugTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeResultDialog =
        useState<({MemoryToolDisplayItem result, String displayValue})?>(null);
    final activeResultActionDialog =
        useState<({MemoryToolDisplayItem result, String displayValue})?>(null);
    final activeCopyValueDialog =
        useState<({MemoryToolDisplayItem result, String displayValue})?>(null);
    final activeOffsetPreviewDialog =
        useState<({MemoryToolDisplayItem result, String displayValue})?>(null);
    final activeInstructionEditor = useState<MemoryToolDisplayItem?>(null);
    final activeAutoChaseDialog = useState<MemoryToolDisplayItem?>(null);
    final activePointerScanDialog = useState<MemoryToolDisplayItem?>(null);
    final activeBreakpointDialog = useState<MemoryToolDisplayItem?>(null);
    final anchorExtent = useState<double>(94.r);
    final centerSliverKey = useMemoized(
      () => GlobalKey(debugLabel: 'memory_tool_browse_center_$focusRequestId'),
      [focusRequestId],
    );
    final savedItemsNotifier = ref.read(memoryToolSavedItemsProvider.notifier);
    final selectedPid = ref.watch(
      memoryToolSelectedProcessProvider.select((value) => value?.pid),
    );
    final instructionHistoryByAddress = ref.watch(
      memoryToolInstructionHistoryProvider.select(
        (state) => selectedPid == null
            ? const <int, MemoryToolInstructionHistoryEntry>{}
            : (state.entriesByPid[selectedPid] ??
                  const <int, MemoryToolInstructionHistoryEntry>{}),
      ),
    );

    final l10n = context.l10n;

    Future<void> copyText(String value) async {
      final copied = await FlutterOverlayWindow.setClipboardData(value);
      if (!context.mounted) return;
      ref
          .read(overlayWindowHostRuntimeProvider.notifier)
          .showToast(copied ? context.l10n.codeCopied : context.l10n.error);
    }

    Future<void> showActionError(Object error) async {
      final message = error.toString().replaceFirst('Exception: ', '').trim();
      await ToastOverlayMessage.show(
        message.isEmpty ? l10n.error : message,
        duration: const Duration(milliseconds: 1600),
      );
    }

    Future<void> saveResultAsValue(MemoryToolDisplayItem result) async {
      final selectedPid = ref.read(memoryToolSelectedProcessProvider)?.pid;
      if (selectedPid == null) {
        return;
      }

      try {
        await savedItemsNotifier.saveResultAsValue(
          pid: selectedPid,
          result: result.toSearchResult(),
          isFrozen: initialFrozenStateByAddress[result.address] ?? false,
          type: result.type,
          bytesLength: result.rawBytes.isEmpty ? 1 : result.rawBytes.length,
        );
        await ToastOverlayMessage.show(
          l10n.memoryToolSavedToSavedMessage(1),
          duration: const Duration(milliseconds: 1200),
        );
      } catch (error) {
        await showActionError(error);
      }
    }

    Future<void> saveResultAsInstruction(MemoryToolDisplayItem result) async {
      final selectedPid = ref.read(memoryToolSelectedProcessProvider)?.pid;
      if (selectedPid == null) {
        return;
      }

      try {
        await savedItemsNotifier.saveResultAsInstruction(
          pid: selectedPid,
          result: result.toSearchResult(),
        );
        await ToastOverlayMessage.show(
          l10n.memoryToolSavedToSavedMessage(1),
          duration: const Duration(milliseconds: 1200),
        );
      } catch (error) {
        await showActionError(error);
      }
    }

    MemoryValuePreview? resolvePreview(MemoryToolDisplayItem result) {
      return livePreviewsAsync.asData?.value[result.address];
    }

    Future<void> previewResultAsValue(MemoryToolDisplayItem result) async {
      try {
        await ref
            .read(memoryToolBrowseControllerProvider.notifier)
            .previewValueFromAddress(
              sourceResult: result.toSearchResult(),
              sourcePreview: resolvePreview(result),
              targetAddress: result.address,
              anchorDisplayValue: result.effectiveDisplayValue,
            );
      } catch (error) {
        await showActionError(error);
      }
    }

    Future<void> previewResultAsInstruction(
      MemoryToolDisplayItem result,
    ) async {
      try {
        await ref
            .read(memoryToolBrowseControllerProvider.notifier)
            .previewInstructionFromAddress(
              sourceResult: result.toSearchResult(),
              sourcePreview: resolvePreview(result),
              targetAddress: result.address,
              anchorDisplayValue: result.effectiveDisplayValue,
            );
      } catch (error) {
        await showActionError(error);
      }
    }

    Future<String?> saveInstructionPatch(
      MemoryToolDisplayItem result,
      String value,
    ) async {
      if (selectedPid == null) {
        return context.l10n.selectApp;
      }

      try {
        final history = ref.read(memoryToolInstructionHistoryProvider.notifier);
        final patchResult = await ref
            .read(memoryValueActionProvider.notifier)
            .patchMemoryInstruction(
              request: MemoryInstructionPatchRequest(
                pid: selectedPid,
                address: result.address,
                instruction: value.trim(),
              ),
            );
        history.record(
          pid: selectedPid,
          address: result.address,
          previousBytes: patchResult.beforeBytes,
          previousDisplayValue: result.effectiveDisplayValue,
        );
        if (!context.mounted) return null;
        activeInstructionEditor.value = null;
        await ToastOverlayMessage.show(
          context.isZh ? '指令已修改' : 'Instruction patched',
          duration: const Duration(milliseconds: 1200),
        );
        return null;
      } catch (error) {
        final message = error.toString().replaceFirst('Exception: ', '').trim();
        return message.isEmpty ? l10n.error : message;
      }
    }

    Widget buildResultTile(MemoryToolDisplayItem result) {
      final displayValue = result.isInstruction
          ? result.effectiveDisplayValue
          : resolveMemoryToolSearchResultDisplayValue(
              result: result.toSearchResult(),
              livePreviewsAsync: livePreviewsAsync,
            );
      return MemoryToolSearchResultTile(
        result: result.toSearchResult(),
        displayValue: displayValue,
        entryKind: result.entryKind,
        instructionText: result.isInstruction
            ? result.effectiveDisplayValue
            : null,
        typeLabelOverride: result.isInstruction
            ? mapMemoryToolEntryTypeLabel(
                type: result.type,
                entryKind: result.entryKind,
                displayValue: displayValue,
              )
            : null,
        previousDisplayValue: result.isInstruction
            ? instructionHistoryByAddress[result.address]?.previousDisplayValue
            : previousValueByAddress[result.address],
        isFrozen: initialFrozenStateByAddress[result.address] ?? false,
        isAnchor: anchorAddress == result.address,
        isSelected: isSelected(result.address),
        onToggleSelection: () {
          onToggleSelection(result);
        },
        onTap: () {
          activeResultActionDialog.value = null;
          if (result.isInstruction) {
            activeInstructionEditor.value = result;
            return;
          }
          activeResultDialog.value = (
            result: result,
            displayValue: displayValue,
          );
        },
        onLongProcess: () {
          activeResultDialog.value = null;
          activeResultActionDialog.value = (
            result: result,
            displayValue: displayValue,
          );
        },
      );
    }

    Widget buildMeasuredAnchorTile(MemoryToolDisplayItem result) {
      return _MeasureSize(
        onChange: (size) {
          if ((anchorExtent.value - size.height).abs() <= 0.5) {
            return;
          }
          anchorExtent.value = size.height;
        },
        child: buildResultTile(result),
      );
    }

    final resolvedAnchorAddress = anchorAddress;
    final anchorIndex = resolvedAnchorAddress == null
        ? -1
        : results.indexWhere(
            (result) => result.address == resolvedAnchorAddress,
          );
    if (anchorIndex < 0 || anchorIndex >= results.length) {
      return const SizedBox.shrink();
    }

    final aboveResults = results.take(anchorIndex).toList(growable: false);
    final anchorResult = results[anchorIndex];
    final belowResults = results.skip(anchorIndex + 1).toList(growable: false);

    return Stack(
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final viewportHeight = constraints.maxHeight;
            final anchorFraction = viewportHeight <= 0
                ? 0.5
                : ((viewportHeight - anchorExtent.value) / 2 / viewportHeight)
                      .clamp(0.0, 1.0)
                      .toDouble();

            return CustomScrollView(
              key: listStorageKey,
              controller: scrollController,
              center: centerSliverKey,
              anchor: anchorFraction,
              slivers: <Widget>[
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final result = aboveResults[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == aboveResults.length - 1 ? 6.r : 4.r,
                      ),
                      child: buildResultTile(result),
                    );
                  }, childCount: aboveResults.length),
                ),
                SliverToBoxAdapter(
                  key: centerSliverKey,
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: belowResults.isEmpty ? 6.r : 4.r,
                    ),
                    child: buildMeasuredAnchorTile(anchorResult),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final result = belowResults[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == belowResults.length - 1 ? 6.r : 4.r,
                      ),
                      child: buildResultTile(result),
                    );
                  }, childCount: belowResults.length),
                ),
              ],
            );
          },
        ),
        if (activeResultDialog.value case final dialog?)
          Positioned.fill(
            child: MemoryToolSearchResultDialog(
              result: dialog.result.toSearchResult(),
              displayValue: dialog.displayValue,
              livePreviewsAsync: livePreviewsAsync,
              processPid: processPid,
              initialFrozenState:
                  initialFrozenStateByAddress[dialog.result.address],
              onClose: () {
                activeResultDialog.value = null;
              },
            ),
          ),
        if (activeResultActionDialog.value case final dialog?)
          Positioned.fill(
            child: MemoryToolSearchResultActionDialog(
              actions: <MemoryToolSearchResultActionItemData>[
                if (onStartAutoChase != null && processPid != null)
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.auto_mode_rounded,
                    title: context.l10n.memoryToolResultActionAutoChaseStatic,
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      activeAutoChaseDialog.value = dialog.result;
                    },
                  ),
                if (onStartPointerScan != null && processPid != null)
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.account_tree_rounded,
                    title: context.l10n.memoryToolResultActionPointerScan,
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      activePointerScanDialog.value = dialog.result;
                    },
                  ),
                if (processPid != null)
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.bug_report_rounded,
                    title: context.isZh ? '断点调试' : 'Breakpoint Debug',
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      activeBreakpointDialog.value = dialog.result;
                    },
                  ),
                if (onJumpToPointer != null &&
                    canInterpretMemoryToolPointer(
                      resolvePreview(dialog.result)?.rawBytes ??
                          dialog.result.rawBytes,
                    ))
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.subdirectory_arrow_right_rounded,
                    title: context.l10n.memoryToolResultActionJumpToPointer,
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      await onJumpToPointer!(
                        dialog.result,
                        resolvePreview(dialog.result),
                        dialog.displayValue,
                      );
                    },
                  ),
                if (onNavigateToAddress != null)
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.calculate_rounded,
                    title: context.l10n.memoryToolResultActionOffsetPreview,
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      activeOffsetPreviewDialog.value = (
                        result: dialog.result,
                        displayValue: dialog.displayValue,
                      );
                    },
                  ),
                if (dialog.result.isInstruction)
                  MemoryToolSearchResultActionItemData(
                    icon: Icons.edit_rounded,
                    title: context.isZh ? '编辑指令' : 'Edit Instruction',
                    onTap: () async {
                      activeResultActionDialog.value = null;
                      activeInstructionEditor.value = dialog.result;
                    },
                  ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.visibility_rounded,
                  title: context.isZh
                      ? '以数值预览此地址'
                      : 'Preview This Address as Value',
                  onTap: () async {
                    await previewResultAsValue(dialog.result);
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.code_rounded,
                  title: context.isZh
                      ? '以汇编预览此地址'
                      : 'Preview This Address as ASM',
                  onTap: () async {
                    await previewResultAsInstruction(dialog.result);
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.save_alt_rounded,
                  title: context.isZh ? '保存为数值条目' : 'Save as Value Entry',
                  onTap: () async {
                    await saveResultAsValue(dialog.result);
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.save_as_rounded,
                  title: context.isZh ? '保存为汇编条目' : 'Save as ASM Entry',
                  onTap: () async {
                    await saveResultAsInstruction(dialog.result);
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.tune_rounded,
                  title: context.l10n.memoryToolResultDetailActionCopyValue,
                  onTap: () async {
                    activeResultActionDialog.value = null;
                    activeCopyValueDialog.value = (
                      result: dialog.result,
                      displayValue: dialog.displayValue,
                    );
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.copy_all_rounded,
                  title:
                      '${context.l10n.memoryToolResultDetailActionCopyAddress}: ${formatMemoryToolSearchResultAddress(dialog.result.address)}',
                  onTap: () async {
                    await copyText(
                      formatMemoryToolSearchResultAddress(
                        dialog.result.address,
                      ),
                    );
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.data_array_rounded,
                  title:
                      '${context.l10n.memoryToolResultActionCopyHex}: ${formatMemoryToolSearchResultHex(resolvePreview(dialog.result)?.rawBytes ?? dialog.result.rawBytes)}',
                  onTap: () async {
                    final preview = resolvePreview(dialog.result);
                    await copyText(
                      formatMemoryToolSearchResultHex(
                        preview?.rawBytes ?? dialog.result.rawBytes,
                      ),
                    );
                    activeResultActionDialog.value = null;
                  },
                ),
                MemoryToolSearchResultActionItemData(
                  icon: Icons.swap_horiz_rounded,
                  title:
                      '${context.l10n.memoryToolResultActionCopyReverseHex}: ${formatMemoryToolSearchResultReverseHex(resolvePreview(dialog.result)?.rawBytes ?? dialog.result.rawBytes)}',
                  onTap: () async {
                    final preview = resolvePreview(dialog.result);
                    await copyText(
                      formatMemoryToolSearchResultReverseHex(
                        preview?.rawBytes ?? dialog.result.rawBytes,
                      ),
                    );
                    activeResultActionDialog.value = null;
                  },
                ),
              ],
              onClose: () {
                activeResultActionDialog.value = null;
              },
            ),
          ),
        if (activeInstructionEditor.value case final result?)
          Positioned.fill(
            child: MemoryToolDebugInstructionEditorDialog(
              initialValue: result.effectiveDisplayValue,
              onSave: (value) async {
                return await saveInstructionPatch(result, value);
              },
              onClose: () {
                activeInstructionEditor.value = null;
              },
            ),
          ),
        if (activeAutoChaseDialog.value case final result?)
          Positioned.fill(
            child: MemoryToolPointerScanDialog(
              pid: processPid!,
              targetAddress: result.address,
              showMaxDepthField: true,
              onConfirmAutoChase: (request, maxDepth) async {
                await onStartAutoChase!(request, maxDepth);
              },
              onClose: () {
                activeAutoChaseDialog.value = null;
              },
            ),
          ),
        if (activePointerScanDialog.value case final result?)
          Positioned.fill(
            child: MemoryToolPointerScanDialog(
              pid: processPid!,
              targetAddress: result.address,
              onConfirm: (request) async {
                await onStartPointerScan!(request);
              },
              onClose: () {
                activePointerScanDialog.value = null;
              },
            ),
          ),
        if (activeBreakpointDialog.value case final result?)
          Positioned.fill(
            child: MemoryToolBreakpointConfigDialog(
              pid: processPid!,
              result: result.toSearchResult(),
              preview: resolvePreview(result),
              onConfirm: (request) async {
                final created = await ref
                    .read(memoryBreakpointActionProvider.notifier)
                    .addMemoryBreakpoint(request: request);
                ref
                    .read(memoryBreakpointSelectedIdProvider.notifier)
                    .set(created.id);
                onOpenDebugTab?.call();
                activeBreakpointDialog.value = null;
              },
              onClose: () {
                activeBreakpointDialog.value = null;
              },
            ),
          ),
        if (activeOffsetPreviewDialog.value case final dialog?)
          Positioned.fill(
            child: MemoryToolOffsetPreviewDialog(
              result: dialog.result.toSearchResult(),
              displayValue: dialog.displayValue,
              livePreviewsAsync: livePreviewsAsync,
              onConfirm: (targetAddress) async {
                activeOffsetPreviewDialog.value = null;
                await onNavigateToAddress!(
                  dialog.result,
                  resolvePreview(dialog.result),
                  dialog.displayValue,
                  targetAddress,
                );
              },
              onClose: () {
                activeOffsetPreviewDialog.value = null;
              },
            ),
          ),
        if (activeCopyValueDialog.value case final dialog?)
          Positioned.fill(
            child: MemoryToolCopyValueDialog(
              result: dialog.result.toSearchResult(),
              displayValue: dialog.displayValue,
              livePreviewsAsync: livePreviewsAsync,
              onClose: () {
                activeCopyValueDialog.value = null;
              },
            ),
          ),
      ],
    );
  }
}

class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _MeasureSizeRenderObject(onChange);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _MeasureSizeRenderObject renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _MeasureSizeRenderObject extends RenderProxyBox {
  _MeasureSizeRenderObject(this.onChange);

  ValueChanged<Size> onChange;
  Size? _previousSize;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _previousSize) {
      return;
    }
    _previousSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onChange(size);
    });
  }
}
