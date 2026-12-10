import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:yaml/yaml.dart';

/// 本地 Skill（SKILL.md 目录格式）
class SkillInfo {
  final String name;
  final String description;
  final String dirPath;

  const SkillInfo({
    required this.name,
    required this.description,
    required this.dirPath,
  });
}

/// 解析好但尚未写入磁盘的技能包
class PendingSkillImport {
  final String name;
  final String description;
  final Map<String, Uint8List> files;

  const PendingSkillImport({
    required this.name,
    required this.description,
    required this.files,
  });
}

class SkillException implements Exception {
  final String message;
  const SkillException(this.message);

  @override
  String toString() => message;
}

class SkillStorageService {
  static const skillFileName = 'SKILL.md';

  /// 安全限制，防止 zip bomb / 超大文件
  static const maxArchiveBytes = 50 * 1024 * 1024;
  static const maxTotalUncompressedBytes = 200 * 1024 * 1024;
  static const maxSingleFileBytes = 50 * 1024 * 1024;
  static const maxFileCount = 5000;
  static const maxNameLength = 64;

  static const _ignoredNames = {'.DS_Store', 'Thumbs.db', 'desktop.ini'};

  Future<Directory> _rootDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'skills'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<SkillInfo>> listSkills() async {
    final root = await _rootDir();
    final skills = <SkillInfo>[];
    await for (final entity in root.list(followLinks: false)) {
      if (entity is! Directory) continue;
      final dirName = p.basename(entity.path);
      if (dirName.startsWith('.')) {
        // 清理异常中断残留的临时/备份目录
        if (dirName.startsWith('.tmp-')) {
          await _safeDelete(entity);
        }
        continue;
      }
      final file = File(p.join(entity.path, skillFileName));
      if (!await file.exists()) continue;
      Map<String, String> meta;
      try {
        meta = parseFrontmatter(await file.readAsString());
      } catch (_) {
        meta = const {};
      }
      skills.add(
        SkillInfo(
          name: dirName,
          description: meta['description'] ?? '',
          dirPath: entity.path,
        ),
      );
    }
    skills.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return skills;
  }

  /// 在后台 isolate 解析 ZIP；一个 ZIP 中可以包含多个技能
  Future<List<PendingSkillImport>> parseZip(Uint8List bytes) {
    if (bytes.length > maxArchiveBytes) {
      throw const SkillException('ZIP 文件过大（上限 50 MB）');
    }
    return Isolate.run(() => parseZipSync(bytes));
  }

  static List<PendingSkillImport> parseZipSync(Uint8List bytes) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const SkillException('不是有效的 ZIP 文件');
    }

    // 收集并校验条目
    final entries = <String, ArchiveFile>{};
    var total = 0;
    for (final f in archive.files) {
      if (!f.isFile || f.isSymbolicLink) continue;
      final path = _normalizeEntry(f.name);
      if (path == null) continue;
      if (entries.length >= maxFileCount) {
        throw const SkillException('ZIP 内文件数量过多');
      }
      if (f.size > maxSingleFileBytes) {
        throw SkillException('文件过大：$path');
      }
      total += f.size;
      if (total > maxTotalUncompressedBytes) {
        throw const SkillException('ZIP 解压后体积过大（上限 200 MB）');
      }
      entries[path] = f;
    }

    // 定位技能根目录：包含 SKILL.md 且不嵌套在其他技能目录内
    final skillDirs = entries.keys
        .where((k) => p.posix.basename(k) == skillFileName)
        .map((k) => p.posix.dirname(k) == '.' ? '' : p.posix.dirname(k))
        .toList()
      ..sort((a, b) => _depth(a).compareTo(_depth(b)));
    if (skillDirs.isEmpty) {
      throw const SkillException('ZIP 中未找到 SKILL.md');
    }
    final roots = <String>[];
    for (final dir in skillDirs) {
      if (roots.any((r) => r.isEmpty || dir.startsWith('$r/'))) continue;
      roots.add(dir);
    }

    final result = <PendingSkillImport>[];
    final names = <String>{};
    for (final root in roots) {
      final prefix = root.isEmpty ? '' : '$root/';
      final skillBytes = _read(entries['$prefix$skillFileName']!);
      final String content;
      try {
        content = utf8.decode(skillBytes);
      } catch (_) {
        throw SkillException('$prefix$skillFileName 不是 UTF-8 文本');
      }
      final meta = parseFrontmatter(content);
      final folderName = root.isEmpty ? null : p.posix.basename(root);
      final rawName = meta['name'] ?? folderName;
      if (rawName == null || rawName.trim().isEmpty) {
        throw SkillException('$prefix$skillFileName 缺少 name 字段');
      }
      final name = sanitizeName(rawName);
      if (!names.add(name)) {
        throw SkillException('ZIP 中存在重名技能：$name');
      }

      final files = <String, Uint8List>{};
      for (final entry in entries.entries) {
        if (!entry.key.startsWith(prefix)) continue;
        files[entry.key.substring(prefix.length)] = _read(entry.value);
      }
      result.add(
        PendingSkillImport(
          name: name,
          description: meta['description'] ?? '',
          files: files,
        ),
      );
    }
    return result;
  }

  /// 返回规范化的相对路径；不安全或需忽略的条目返回 null
  static String? _normalizeEntry(String raw) {
    final name = raw.replaceAll('\\', '/');
    if (name.startsWith('/') || RegExp(r'^[a-zA-Z]:').hasMatch(name)) {
      return null;
    }
    final parts = name.split('/').where((s) => s.isNotEmpty && s != '.');
    if (parts.isEmpty) return null;
    for (final part in parts) {
      if (part == '..' || part == '__MACOSX' || part.startsWith('._')) {
        return null;
      }
    }
    if (_ignoredNames.contains(parts.last)) return null;
    return parts.join('/');
  }

  static int _depth(String dir) => dir.isEmpty ? 0 : dir.split('/').length;

  static Uint8List _read(ArchiveFile f) => f.content;

  Future<bool> exists(String name) async {
    final root = await _rootDir();
    return Directory(p.join(root.path, name)).exists();
  }

  /// 原子安装：先写入临时目录，再替换，失败时回滚
  Future<void> install(PendingSkillImport pending) async {
    final root = await _rootDir();
    final target = Directory(p.join(root.path, pending.name));
    if (!p.isWithin(root.path, target.path)) {
      throw SkillException('非法技能名：${pending.name}');
    }
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final temp = Directory(p.join(root.path, '.tmp-$stamp'));
    final backup = Directory(p.join(root.path, '.bak-$stamp'));

    try {
      for (final entry in pending.files.entries) {
        final file = File(p.joinAll([temp.path, ...entry.key.split('/')]));
        if (!p.isWithin(temp.path, file.path)) {
          throw SkillException('非法文件路径：${entry.key}');
        }
        await file.parent.create(recursive: true);
        await file.writeAsBytes(entry.value, flush: true);
      }
    } catch (e) {
      await _safeDelete(temp);
      rethrow;
    }

    final hadOld = await target.exists();
    try {
      if (hadOld) await target.rename(backup.path);
      await temp.rename(target.path);
    } catch (e) {
      await _safeDelete(temp);
      if (hadOld && await backup.exists() && !await target.exists()) {
        await backup.rename(target.path);
      }
      throw SkillException('写入技能失败：$e');
    }
    if (hadOld) await _safeDelete(backup);
  }

  /// 在后台 isolate 打包 ZIP，内部以技能目录名作为顶层目录
  Future<Uint8List> exportZip(SkillInfo skill) async {
    final dirPath = skill.dirPath;
    if (!await File(p.join(dirPath, skillFileName)).exists()) {
      throw const SkillException('技能目录中缺少 SKILL.md');
    }
    return Isolate.run(() async {
      final dir = Directory(dirPath);
      final folder = p.basename(dirPath);
      final archive = Archive();
      await for (final entity
          in dir.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        if (_ignoredNames.contains(p.basename(entity.path))) continue;
        final relative = p
            .relative(entity.path, from: dirPath)
            .replaceAll('\\', '/');
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile('$folder/$relative', bytes.length, bytes));
      }
      return Uint8List.fromList(ZipEncoder().encode(archive));
    });
  }

  /// AI 创建技能时的限制
  static const maxCreateFiles = 50;
  static const maxCreateTotalChars = 1024 * 1024;

  /// 直接创建（或覆盖）技能：自动生成 frontmatter，复用 [install] 原子写入。
  /// [files] 为附属文件（相对技能根目录的路径 -> 文本内容），不可包含 SKILL.md。
  Future<SkillInfo> createSkill({
    required String name,
    required String description,
    required String body,
    Map<String, String> files = const {},
    bool overwrite = false,
  }) async {
    if (name.trim().isEmpty) {
      throw const SkillException('技能名不能为空');
    }
    final safeName = sanitizeName(name);
    final desc = description.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (desc.isEmpty) {
      throw const SkillException('description 不能为空');
    }
    final content = _stripFrontmatter(body).trim();
    if (content.isEmpty) {
      throw const SkillException('SKILL.md 正文不能为空');
    }
    if (files.length > maxCreateFiles) {
      throw const SkillException('附属文件数量过多（上限 $maxCreateFiles）');
    }
    if (!overwrite && await exists(safeName)) {
      throw SkillException('技能已存在：$safeName（如需覆盖请设置 overwrite=true）');
    }

    // jsonEncode 输出的双引号字符串同时是合法的 YAML 标量，可安全转义引号/换行等
    final skillMd = StringBuffer()
      ..writeln('---')
      ..writeln('name: ${jsonEncode(safeName)}')
      ..writeln('description: ${jsonEncode(desc)}')
      ..writeln('---')
      ..writeln()
      ..writeln(content);
    final skillText = skillMd.toString();

    final out = <String, Uint8List>{
      skillFileName: Uint8List.fromList(utf8.encode(skillText)),
    };
    var total = skillText.length;
    for (final entry in files.entries) {
      final path = _normalizeEntry(entry.key);
      if (path == null) {
        throw SkillException('非法文件路径：${entry.key}');
      }
      if (path == skillFileName) {
        throw const SkillException('files 中不能包含 SKILL.md，请通过 content 传入正文');
      }
      total += entry.value.length;
      if (total > maxCreateTotalChars) {
        throw const SkillException('技能内容过大（上限约 1M 字符）');
      }
      out[path] = Uint8List.fromList(utf8.encode(entry.value));
    }

    await install(
      PendingSkillImport(name: safeName, description: desc, files: out),
    );
    final root = await _rootDir();
    return SkillInfo(
      name: safeName,
      description: desc,
      dirPath: p.join(root.path, safeName),
    );
  }

  /// 去掉正文开头已有的 frontmatter（由 [createSkill] 统一生成）
  static String _stripFrontmatter(String content) {
    final text = content.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n');
    return text.replaceFirst(
      RegExp(r'^\s*---[ \t]*\n[\s\S]*?\n---[ \t]*(\n|$)'),
      '',
    );
  }

  static const maxReadChars = 60000;

  /// 解析技能目录，name 必须是已安装技能的目录名
  Future<Directory> _skillDir(String name) async {
    final root = await _rootDir();
    final dir = Directory(p.join(root.path, name.trim()));
    if (name.trim().isEmpty ||
        !p.isWithin(root.path, dir.path) ||
        !await File(p.join(dir.path, skillFileName)).exists()) {
      throw SkillException('技能不存在：$name');
    }
    return dir;
  }

  /// 读取技能完整 SKILL.md，并附带目录内文件清单
  Future<String> readSkill(String name) async {
    final dir = await _skillDir(name);
    final content = await File(p.join(dir.path, skillFileName)).readAsString();
    final files = <String>[];
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      final rel = p.relative(e.path, from: dir.path).replaceAll('\\', '/');
      if (rel != skillFileName) files.add(rel);
    }
    files.sort();
    final buffer = StringBuffer(_truncate(content));
    if (files.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..writeln('---')
        ..writeln('Files in this skill (read with read_skill_file):')
        ..writeAll(files.map((f) => '- $f'), '\n');
    }
    return buffer.toString();
  }

  /// 读取技能目录内的文本文件，路径限制在技能目录内
  Future<String> readSkillFile(String name, String relativePath) async {
    final dir = await _skillDir(name);
    final normalized = _normalizeEntry(relativePath);
    if (normalized == null) {
      throw SkillException('非法路径：$relativePath');
    }
    final file = File(p.joinAll([dir.path, ...normalized.split('/')]));
    if (!p.isWithin(dir.path, file.path) || !await file.exists()) {
      throw SkillException('文件不存在：$relativePath');
    }
    if (await FileSystemEntity.isLink(file.path)) {
      throw SkillException('不支持读取符号链接：$relativePath');
    }
    final bytes = await file.readAsBytes();
    try {
      return _truncate(utf8.decode(bytes));
    } catch (_) {
      return '[binary file, ${bytes.length} bytes]';
    }
  }

  static String _truncate(String s) => s.length <= maxReadChars
      ? s
      : '${s.substring(0, maxReadChars)}\n\n[truncated, ${s.length} chars total]';

  Future<void> delete(SkillInfo skill) async {
    final root = await _rootDir();
    if (!p.isWithin(root.path, skill.dirPath)) return;
    await _safeDelete(Directory(skill.dirPath));
  }

  static Future<void> _safeDelete(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }

  /// 解析 SKILL.md 开头的 YAML frontmatter（支持多行/引号等完整 YAML）
  static Map<String, String> parseFrontmatter(String content) {
    final text = content.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n');
    final match = RegExp(r'^\s*---[ \t]*\n([\s\S]*?)\n---[ \t]*(\n|$)')
        .firstMatch(text);
    if (match == null) return {};
    try {
      final doc = loadYaml(match.group(1)!);
      if (doc is! YamlMap) return {};
      final result = <String, String>{};
      doc.forEach((key, value) {
        if (key is String && value != null && value is! YamlNode) {
          final s = value.toString().trim();
          if (s.isNotEmpty) result[key] = s;
        }
      });
      return result;
    } catch (_) {
      throw const SkillException('SKILL.md 的 frontmatter 不是合法 YAML');
    }
  }

  static String sanitizeName(String name) {
    var cleaned = name
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F\s]+'), '-')
        .replaceAll(RegExp(r'^[.\-]+|[.\-]+$'), '');
    if (cleaned.length > maxNameLength) {
      cleaned = cleaned.substring(0, maxNameLength);
    }
    return cleaned.isEmpty ? 'skill' : cleaned;
  }
}
