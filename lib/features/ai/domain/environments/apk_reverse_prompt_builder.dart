import 'dart:io';

import 'package:JsxposedX/features/ai/data/prompts/system_prompts.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_context.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// 已导出到设备本地的 API 手册路径（供 shell_exec 检索）
class AiManualBundle {
  const AiManualBundle({
    required this.xposedManualPath,
    required this.fridaManualPath,
  });

  final String xposedManualPath;
  final String fridaManualPath;
}

class ApkReversePromptBuilder {
  ApkReversePromptBuilder({bool isZh = true})
    : _isZh = isZh,
      _withTools = false;

  bool _isZh;
  AiApkContext? _apkContext;
  AiManualBundle? _manualBundle;
  bool _withTools;

  ApkReversePromptBuilder lang(bool isZh) {
    _isZh = isZh;
    return this;
  }

  ApkReversePromptBuilder withApkContext(AiApkContext context) {
    _apkContext = context;
    return this;
  }

  /// 注入本地手册检索指引：脚本生成前由模型通过 shell_exec 按需查阅，
  /// 避免把整份 API 手册拼接进每轮系统提示词。
  ApkReversePromptBuilder withManualBundle(AiManualBundle bundle) {
    _manualBundle = bundle;
    return this;
  }

  ApkReversePromptBuilder withTools() {
    _withTools = true;
    return this;
  }

  String buildSystemPrompt() {
    final buffer = StringBuffer();
    buffer.writeln(
      _isZh ? SystemPrompts.reverseRoleZh : SystemPrompts.reverseRoleEn,
    );

    if (_apkContext != null) {
      buffer
        ..writeln()
        ..writeln(_apkContext!.toPromptText(isZh: _isZh));
    }

    if (_withTools) {
      buffer.writeln(
        _isZh ? SystemPrompts.toolGuideZh : SystemPrompts.toolGuideEn,
      );
    }

    if (_manualBundle != null) {
      final guide =
          (_isZh ? SystemPrompts.manualGuideZh : SystemPrompts.manualGuideEn)
              .replaceAll('{xposedPath}', _manualBundle!.xposedManualPath)
              .replaceAll('{fridaPath}', _manualBundle!.fridaManualPath);
      buffer.writeln(guide);
    }

    buffer.writeln(
      _isZh ? SystemPrompts.scriptRulesZh : SystemPrompts.scriptRulesEn,
    );

    buffer.writeln(
      _isZh ? SystemPrompts.outputGuideZh : SystemPrompts.outputGuideEn,
    );
    return buffer.toString();
  }

  /// 按语言导出对应版本的 API 手册到设备本地（英文界面导英文手册，
  /// 避免模型在英文会话中检索中文手册）。
  static Future<AiManualBundle> exportManualBundle({bool isZh = true}) async {
    final manualDirectory = await _resolveManualDirectory();

    final xposedAsset = isZh
        ? 'assets/raws/JsxposedX_API.md'
        : 'assets/raws/JsxposedX_API_en.md';
    final fridaAsset = isZh
        ? 'assets/raws/Frida_API.md'
        : 'assets/raws/Frida_API_en.md';
    final xposedPath = '${manualDirectory.path}/JsxposedX_API.md';
    final fridaPath = '${manualDirectory.path}/Frida_API.md';
    await _copyAsset(xposedAsset, xposedPath);
    await _copyAsset(fridaAsset, fridaPath);
    return AiManualBundle(
      xposedManualPath: xposedPath,
      fridaManualPath: fridaPath,
    );
  }

  /// 手册目录优先落在外置私有目录
  /// （`/storage/emulated/0/Android/data/<pkg>/files/ai_manuals`）。
  ///
  /// 内置目录 `/data/user/0/<pkg>/files` 是 0700 且归应用 uid，非 su 的
  /// shell_exec 子进程读不到（Permission denied），模型只能拿到裸 exit 0；
  /// 外置私有目录同属应用自身，无需 root 即可 grep/sed。外置不可用时
  /// 回落到内置目录（此时只能靠 read_file 走 root 读取）。
  static Future<Directory> _resolveManualDirectory() async {
    try {
      final external = await getExternalStorageDirectory();
      if (external != null) {
        final candidate = Directory('${external.path}/ai_manuals');
        await candidate.create(recursive: true);
        return candidate;
      }
    } catch (_) {
      // 外置存储未挂载（或桌面端不支持），走回落分支。
    }
    final support = await getApplicationSupportDirectory();
    final fallback = Directory('${support.path}/ai_manuals');
    await fallback.create(recursive: true);
    return fallback;
  }

  /// 进程内已确认「目标文件内容与资源一致」的组合键（资源路径|目标路径）。
  ///
  /// 手册动辄数百 KB，每次初始化都全量重写既慢又浪费闪存，因此首次比对
  /// 通过后就跳过后续写盘。键里带上资源路径，避免中英文手册写到同一个
  /// 目标文件名时互相误判（两个语言版本的落盘文件名相同）。
  static final Set<String> _syncedTargets = <String>{};

  static Future<void> _copyAsset(String assetPath, String targetPath) async {
    final syncKey = '$assetPath|$targetPath';
    if (_syncedTargets.contains(syncKey)) {
      return;
    }
    final content = await rootBundle.loadString(assetPath);
    final target = File(targetPath);
    if (await target.exists()) {
      try {
        // 内容一致就不写：绝大多数重进页面命中这条分支。
        if (await target.readAsString() == content) {
          _syncedTargets.add(syncKey);
          return;
        }
      } on FileSystemException {
        // 读不出来就当作不一致，走下面的重写兜底。
      }
    }
    await target.writeAsString(content, flush: true);
    _syncedTargets.add(syncKey);
  }
}
