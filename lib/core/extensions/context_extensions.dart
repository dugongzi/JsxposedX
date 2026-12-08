import 'package:JsxposedX/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// BuildContext 扩展
/// 提供快捷访问国际化、主题等常用功能
extension BuildContextExtensions on BuildContext {
  /// 快捷访问国际化
  /// 用法: context.l10n.home
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// 快捷访问主题
  /// 用法: context.theme.primaryColor
  ThemeData get theme => Theme.of(this);

  /// 快捷访问文字主题
  /// 用法: context.textTheme.bodyLarge
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// 快捷访问颜色方案
  /// 用法: context.colorScheme.primary
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// 判断当前语言是否为英文
  /// 用法: if (context.isEnglish) { ... }
  bool get isEnglish => Localizations.localeOf(this).languageCode == 'en';

  /// 判断当前语言是否为中文
  /// 用法: if (context.isChinese) { ... }
  bool get isChinese => Localizations.localeOf(this).languageCode == 'zh';

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  double get screenWidth => MediaQuery.of(this).size.width;

  double get screenHeight => MediaQuery.of(this).size.height;

  String get location => GoRouterState.of(this).matchedLocation;

  /// 用法: context.languageCode  // 返回 'zh' 或 'en'
  String get languageCode => Localizations.localeOf(this).languageCode;

  bool get isZh => Localizations.localeOf(this).languageCode == 'zh';

  bool get isEn => Localizations.localeOf(this).languageCode == 'en';
}
