import 'package:JsxposedX/features/skill/data/skill_storage_service.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final skillStorageServiceProvider = Provider<SkillStorageService>(
  (ref) => SkillStorageService(),
);

final skillListProvider = FutureProvider.autoDispose<List<SkillInfo>>(
  (ref) => ref.watch(skillStorageServiceProvider).listSkills(),
);
