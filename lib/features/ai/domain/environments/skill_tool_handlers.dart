import 'dart:convert';

import 'package:JsxposedX/features/ai/domain/contracts/ai_chat_tool_handler.dart';
import 'package:JsxposedX/features/ai/domain/environments/ai_tool_runtime_context.dart';
import 'package:JsxposedX/features/ai/domain/models/ai_tool_call.dart';
import 'package:JsxposedX/features/skill/data/skill_storage_service.dart';

/// 构建注入系统提示词的技能清单（仅 name + description，按需加载正文）
class SkillPromptBuilder {
  SkillPromptBuilder._();

  static const _maxDescriptionChars = 300;

  static Future<String> build({
    required bool isZh,
    SkillStorageService? service,
  }) async {
    List<SkillInfo> skills;
    try {
      skills = await (service ?? SkillStorageService()).listSkills();
    } catch (_) {
      return '';
    }
    if (skills.isEmpty) return '';

    final buffer = StringBuffer();
    if (isZh) {
      buffer
        ..writeln('## 可用技能（Skills）')
        ..writeln('以下是用户安装的技能。当用户的请求与某个技能的描述相关时，'
            '先调用 `read_skill` 读取该技能的完整说明，再严格按说明执行；'
            '说明中引用的其他文件用 `read_skill_file` 读取。'
            '不要凭技能名称猜测其内容，与请求无关的技能不要读取。');
    } else {
      buffer
        ..writeln('## Available Skills')
        ..writeln('The user has installed the skills below. When a request '
            'matches a skill description, first call `read_skill` to load '
            'its full instructions and follow them; read files it references '
            'with `read_skill_file`. Do not guess a skill\'s content from its '
            'name, and do not load unrelated skills.');
    }
    buffer.writeln();
    for (final skill in skills) {
      var desc = skill.description.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (desc.length > _maxDescriptionChars) {
        desc = '${desc.substring(0, _maxDescriptionChars)}…';
      }
      buffer.writeln(desc.isEmpty ? '- ${skill.name}' : '- ${skill.name}: $desc');
    }
    return buffer.toString().trimRight();
  }
}

class ReadSkillHandler implements AiChatToolHandler {
  ReadSkillHandler(this.context, {SkillStorageService? service})
    : _service = service ?? SkillStorageService();

  final ApkReverseToolRuntimeContext context;
  final SkillStorageService _service;

  @override
  String get toolName => 'read_skill';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final name = call.getString('name').trim();
    if (name.isEmpty) throw ArgumentError('name 不能为空 / name is required');
    return _service.readSkill(name);
  }
}

class ReadSkillFileHandler implements AiChatToolHandler {
  ReadSkillFileHandler(this.context, {SkillStorageService? service})
    : _service = service ?? SkillStorageService();

  final ApkReverseToolRuntimeContext context;
  final SkillStorageService _service;

  @override
  String get toolName => 'read_skill_file';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final name = call.getString('name').trim();
    final path = call.getString('path').trim();
    if (name.isEmpty || path.isEmpty) {
      throw ArgumentError('name 和 path 不能为空 / name and path are required');
    }
    return _service.readSkillFile(name, path);
  }
}

class CreateSkillHandler implements AiChatToolHandler {
  CreateSkillHandler(this.context, {SkillStorageService? service})
    : _service = service ?? SkillStorageService();

  final ApkReverseToolRuntimeContext context;
  final SkillStorageService _service;

  @override
  String get toolName => 'create_skill';

  @override
  Future<String> handle(
    AiToolCall call, {
    AiToolProgressCallback? onProgress,
  }) async {
    final name = call.getString('name').trim();
    final description = call.getString('description').trim();
    final content = call.getString('content');
    if (name.isEmpty || description.isEmpty || content.trim().isEmpty) {
      throw ArgumentError(
        'name、description、content 不能为空 / '
        'name, description and content are required',
      );
    }
    final files = _parseFiles(call.arguments['files']);
    final overwrite = call.getBool('overwrite');

    onProgress?.call('正在写入技能 $name… / Writing skill $name…');
    final info = await _service.createSkill(
      name: name,
      description: description,
      body: content,
      files: files,
      overwrite: overwrite,
    );

    final buffer = StringBuffer()
      ..writeln('技能已创建 / Skill created: ${info.name}')
      ..writeln('description: ${info.description}')
      ..writeln('files:')
      ..writeln('- ${SkillStorageService.skillFileName}');
    for (final path in files.keys) {
      buffer.writeln('- $path');
    }
    if (info.name != name) {
      buffer.writeln('注意：技能名已规范化为 "${info.name}" / '
          'Note: name was normalized to "${info.name}"');
    }
    buffer.write('可用 read_skill 校验内容；新技能将在下次会话出现在技能清单中。 / '
        'Verify with read_skill; it will appear in the skill list next session.');
    return buffer.toString();
  }

  /// files 支持 JSON 对象，或 JSON 字符串：{"references/a.md": "..."}
  static Map<String, String> _parseFiles(Object? raw) {
    if (raw == null) return const {};
    Object? decoded = raw;
    if (raw is String) {
      if (raw.trim().isEmpty) return const {};
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        throw ArgumentError('files 必须是 JSON 对象 / files must be a JSON object');
      }
    }
    if (decoded is! Map) {
      throw ArgumentError('files 必须是 JSON 对象 / files must be a JSON object');
    }
    final result = <String, String>{};
    decoded.forEach((key, value) {
      if (value is! String) {
        throw ArgumentError(
          'files["$key"] 必须是字符串 / files["$key"] must be a string',
        );
      }
      result[key.toString()] = value;
    });
    return result;
  }
}
