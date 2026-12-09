import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// 应用名称
  ///
  /// In zh, this message translates to:
  /// **'JSXPOSEDX'**
  String get appName;

  /// PC 端侧边栏-设备连接
  ///
  /// In zh, this message translates to:
  /// **'设备连接'**
  String get desktopNavDeviceConnection;

  /// PC 端侧边栏-工作台
  ///
  /// In zh, this message translates to:
  /// **'工作台'**
  String get desktopNavWorkbench;

  /// PC 端侧边栏-设置
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get desktopNavSettings;

  /// PC 端-切换到浅色模式
  ///
  /// In zh, this message translates to:
  /// **'浅色模式'**
  String get desktopThemeSwitchToLight;

  /// PC 端-切换到深色模式
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get desktopThemeSwitchToDark;

  /// PC 端-功能待实现占位
  ///
  /// In zh, this message translates to:
  /// **'功能待实现'**
  String get desktopFeatureTodo;

  /// PC 端-手动检查更新
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get desktopUpdateCheck;

  /// PC 端-检查更新设置项说明
  ///
  /// In zh, this message translates to:
  /// **'检查 JsxposedX 是否有新版本'**
  String get desktopUpdateCheckDescription;

  /// PC 端-显示与手机版统一的当前版本
  ///
  /// In zh, this message translates to:
  /// **'当前版本 {version} ({buildNumber})'**
  String desktopCurrentVersion(String version, String buildNumber);

  /// PC 端-没有可用更新提示
  ///
  /// In zh, this message translates to:
  /// **'当前已是最新版本'**
  String get desktopUpdateLatest;

  /// PC 端-检查更新失败提示
  ///
  /// In zh, this message translates to:
  /// **'检查更新失败，请稍后重试'**
  String get desktopUpdateCheckFailed;

  /// PC 端-设备连接状态-已连接
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get desktopConnectionConnected;

  /// 手机端-首页-电脑连接卡片标题
  ///
  /// In zh, this message translates to:
  /// **'电脑连接'**
  String get homeDesktopCardTitle;

  /// 手机端-首页-未连接电脑端
  ///
  /// In zh, this message translates to:
  /// **'等待电脑端连接'**
  String get homeDesktopCardDisconnected;

  /// 手机端-首页-已连接电脑端设备数量
  ///
  /// In zh, this message translates to:
  /// **'{count} 台设备'**
  String homeDesktopCardDeviceCount(int count);

  /// PC 端-设备连接状态-连接中
  ///
  /// In zh, this message translates to:
  /// **'连接中…'**
  String get desktopConnectionConnecting;

  /// PC 端-设备未连接状态
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get desktopConnectionDisconnected;

  /// PC 端-通过 ADB 完成应用连接
  ///
  /// In zh, this message translates to:
  /// **'已通过 ADB 连接 {device}'**
  String desktopConnectionAdbActive(String device);

  /// PC 端-设备连接按钮
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get desktopConnectionConnect;

  /// PC 端-设备断开按钮
  ///
  /// In zh, this message translates to:
  /// **'断开'**
  String get desktopConnectionDisconnect;

  /// PC 端-设备连接地址输入提示
  ///
  /// In zh, this message translates to:
  /// **'手机端地址'**
  String get desktopConnectionAddressHint;

  /// PC 端-通过 ADB 端口转发连接
  ///
  /// In zh, this message translates to:
  /// **'ADB'**
  String get desktopConnectionAdb;

  /// PC 端-通过 Wi-Fi 地址连接
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi'**
  String get desktopConnectionWifi;

  /// PC 端-刷新 ADB 设备列表
  ///
  /// In zh, this message translates to:
  /// **'刷新设备'**
  String get desktopConnectionRefresh;

  /// PC 端-ADB 设备未授权提示
  ///
  /// In zh, this message translates to:
  /// **'设备未授权，请在手机上允许 USB 调试'**
  String get desktopConnectionDeviceUnauthorized;

  /// PC 端-设备列表标题
  ///
  /// In zh, this message translates to:
  /// **'设备列表'**
  String get desktopDeviceListTitle;

  /// PC 端-设备列表为空提示
  ///
  /// In zh, this message translates to:
  /// **'未发现设备，请连接手机或点击刷新'**
  String get desktopDeviceListEmpty;

  /// PC 端-ADB 无线配对地址输入提示
  ///
  /// In zh, this message translates to:
  /// **'配对地址，例如 192.168.1.2:37099'**
  String get desktopConnectionPairAddressHint;

  /// PC 端-ADB 无线配对码输入提示
  ///
  /// In zh, this message translates to:
  /// **'配对码'**
  String get desktopConnectionPairCodeHint;

  /// PC 端-执行 ADB 无线配对
  ///
  /// In zh, this message translates to:
  /// **'配对'**
  String get desktopConnectionPair;

  /// PC 端-ADB 无线连接地址输入提示
  ///
  /// In zh, this message translates to:
  /// **'连接地址，例如 192.168.1.2:5555'**
  String get desktopConnectionAdbAddressHint;

  /// PC 端-执行 ADB 无线连接
  ///
  /// In zh, this message translates to:
  /// **'连接 ADB'**
  String get desktopConnectionAdbConnect;

  /// PC 端-打开 ADB 配对和无线连接设置
  ///
  /// In zh, this message translates to:
  /// **'ADB 设置'**
  String get desktopConnectionAdbSettings;

  /// PC 端-打开 ADB 配置入口
  ///
  /// In zh, this message translates to:
  /// **'配置 ADB 配对与无线连接'**
  String get desktopConnectionConfigureAdb;

  /// PC 端-通过 ADB 完成设备连接
  ///
  /// In zh, this message translates to:
  /// **'通过 ADB 连接'**
  String get desktopConnectionConnectAdb;

  /// PC 端-通过 Wi-Fi 连接手机服务
  ///
  /// In zh, this message translates to:
  /// **'通过 Wi-Fi 连接'**
  String get desktopConnectionConnectWifi;

  /// PC 端-ADB 配对设置分组标题
  ///
  /// In zh, this message translates to:
  /// **'无线调试配对'**
  String get desktopConnectionPairSection;

  /// PC 端-ADB 无线连接设置分组标题
  ///
  /// In zh, this message translates to:
  /// **'无线连接'**
  String get desktopConnectionWirelessSection;

  /// PC 端-ADB 配对成功后的下一步提示
  ///
  /// In zh, this message translates to:
  /// **'配对成功。配对不会让设备直接出现在列表中，请在手机无线调试页面查看“IP 地址和端口”，填入下方连接地址后点击“连接 ADB”。注意：连接端口通常与配对端口不同。'**
  String get desktopConnectionPairNextStep;

  /// No description provided for @desktopSettingsAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get desktopSettingsAppearance;

  /// No description provided for @desktopSettingsColorTheme.
  ///
  /// In zh, this message translates to:
  /// **'颜色主题'**
  String get desktopSettingsColorTheme;

  /// No description provided for @desktopSettingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get desktopSettingsThemeDark;

  /// No description provided for @desktopSettingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get desktopSettingsThemeLight;

  /// No description provided for @desktopSettingsDisplayLanguage.
  ///
  /// In zh, this message translates to:
  /// **'显示语言'**
  String get desktopSettingsDisplayLanguage;

  /// No description provided for @desktopSettingsApplication.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get desktopSettingsApplication;

  /// No description provided for @desktopSettingsCommunity.
  ///
  /// In zh, this message translates to:
  /// **'社区'**
  String get desktopSettingsCommunity;

  /// No description provided for @desktopSettingsCommunityDescription.
  ///
  /// In zh, this message translates to:
  /// **'获取教程与社区支持'**
  String get desktopSettingsCommunityDescription;

  /// No description provided for @desktopSettingsCommunityForum.
  ///
  /// In zh, this message translates to:
  /// **'沐雪 AI'**
  String get desktopSettingsCommunityForum;

  /// No description provided for @desktopSettingsOfficialMirror.
  ///
  /// In zh, this message translates to:
  /// **'官方中转站'**
  String get desktopSettingsOfficialMirror;

  /// No description provided for @desktopSettingsJoinDiscord.
  ///
  /// In zh, this message translates to:
  /// **'加入 Discord'**
  String get desktopSettingsJoinDiscord;

  /// No description provided for @desktopSettingsJoinQQGroup.
  ///
  /// In zh, this message translates to:
  /// **'加入 QQ 群'**
  String get desktopSettingsJoinQQGroup;

  /// No description provided for @desktopSettingsTargetRange.
  ///
  /// In zh, this message translates to:
  /// **'靶场'**
  String get desktopSettingsTargetRange;

  /// No description provided for @desktopSettingsFollowAuthor.
  ///
  /// In zh, this message translates to:
  /// **'关注作者'**
  String get desktopSettingsFollowAuthor;

  /// No description provided for @desktopSettingsMorePlatforms.
  ///
  /// In zh, this message translates to:
  /// **'查看更多平台'**
  String get desktopSettingsMorePlatforms;

  /// No description provided for @desktopSettingsAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get desktopSettingsAbout;

  /// No description provided for @desktopSettingsOfficialSite.
  ///
  /// In zh, this message translates to:
  /// **'官网'**
  String get desktopSettingsOfficialSite;

  /// No description provided for @desktopSettingsOfficialSiteHint.
  ///
  /// In zh, this message translates to:
  /// **'获取最新教程'**
  String get desktopSettingsOfficialSiteHint;

  /// No description provided for @desktopSettingsRepository.
  ///
  /// In zh, this message translates to:
  /// **'仓库'**
  String get desktopSettingsRepository;

  /// No description provided for @desktopSettingsWechat.
  ///
  /// In zh, this message translates to:
  /// **'微信公众号'**
  String get desktopSettingsWechat;

  /// No description provided for @desktopDeviceDefaultName.
  ///
  /// In zh, this message translates to:
  /// **'Android 设备'**
  String get desktopDeviceDefaultName;

  /// No description provided for @desktopDeviceSummary.
  ///
  /// In zh, this message translates to:
  /// **'{manufacturer} · API {api} · {abi}'**
  String desktopDeviceSummary(String manufacturer, String api, String abi);

  /// No description provided for @desktopDeviceCapabilities.
  ///
  /// In zh, this message translates to:
  /// **'设备能力'**
  String get desktopDeviceCapabilities;

  /// No description provided for @desktopExplorerTitle.
  ///
  /// In zh, this message translates to:
  /// **'资源管理器'**
  String get desktopExplorerTitle;

  /// No description provided for @desktopExplorerNewScript.
  ///
  /// In zh, this message translates to:
  /// **'新建脚本'**
  String get desktopExplorerNewScript;

  /// No description provided for @desktopExplorerLocalScripts.
  ///
  /// In zh, this message translates to:
  /// **'本地脚本'**
  String get desktopExplorerLocalScripts;

  /// No description provided for @desktopExplorerDescription.
  ///
  /// In zh, this message translates to:
  /// **'脚本保存在电脑本地，并在所选设备上运行。'**
  String get desktopExplorerDescription;

  /// No description provided for @desktopExplorerFridaScripts.
  ///
  /// In zh, this message translates to:
  /// **'Frida 脚本'**
  String get desktopExplorerFridaScripts;

  /// No description provided for @desktopExplorerXposedScripts.
  ///
  /// In zh, this message translates to:
  /// **'Xposed 脚本'**
  String get desktopExplorerXposedScripts;

  /// No description provided for @desktopExplorerNoScripts.
  ///
  /// In zh, this message translates to:
  /// **'暂无脚本'**
  String get desktopExplorerNoScripts;

  /// No description provided for @desktopEditorSaveAndRun.
  ///
  /// In zh, this message translates to:
  /// **'保存并运行（Ctrl/Cmd+S）'**
  String get desktopEditorSaveAndRun;

  /// No description provided for @desktopEditorRunning.
  ///
  /// In zh, this message translates to:
  /// **'已保存并在设备上运行'**
  String get desktopEditorRunning;

  /// No description provided for @desktopEditorRestartApp.
  ///
  /// In zh, this message translates to:
  /// **'保存后重启目标应用'**
  String get desktopEditorRestartApp;

  /// No description provided for @desktopEditorRunScript.
  ///
  /// In zh, this message translates to:
  /// **'在设备上运行此脚本'**
  String get desktopEditorRunScript;

  /// No description provided for @desktopEditorOptions.
  ///
  /// In zh, this message translates to:
  /// **'脚本设置'**
  String get desktopEditorOptions;

  /// No description provided for @desktopEditorUntitled.
  ///
  /// In zh, this message translates to:
  /// **'未选择脚本'**
  String get desktopEditorUntitled;

  /// No description provided for @desktopEditorLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'脚本读取失败'**
  String get desktopEditorLoadFailed;

  /// No description provided for @desktopEditorCreateScript.
  ///
  /// In zh, this message translates to:
  /// **'新建或打开本地脚本'**
  String get desktopEditorCreateScript;

  /// No description provided for @desktopEditorConnectDevice.
  ///
  /// In zh, this message translates to:
  /// **'连接设备后开始'**
  String get desktopEditorConnectDevice;

  /// No description provided for @desktopEditorDescription.
  ///
  /// In zh, this message translates to:
  /// **'脚本保留在电脑中，并同步到所选设备执行。'**
  String get desktopEditorDescription;

  /// No description provided for @desktopOutputTitle.
  ///
  /// In zh, this message translates to:
  /// **'输出'**
  String get desktopOutputTitle;

  /// No description provided for @desktopOutputEmpty.
  ///
  /// In zh, this message translates to:
  /// **'运行日志将实时显示在此处。'**
  String get desktopOutputEmpty;

  /// No description provided for @desktopOutputRequestCompleted.
  ///
  /// In zh, this message translates to:
  /// **'请求 {requestId} 已完成'**
  String desktopOutputRequestCompleted(String requestId);

  /// No description provided for @desktopOutputExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开输出面板'**
  String get desktopOutputExpand;

  /// No description provided for @desktopOutputCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起输出面板'**
  String get desktopOutputCollapse;

  /// No description provided for @desktopShellHint.
  ///
  /// In zh, this message translates to:
  /// **'输入 shell 命令，↑ 切换历史'**
  String get desktopShellHint;

  /// No description provided for @desktopShellSuTooltip.
  ///
  /// In zh, this message translates to:
  /// **'以 su（root）执行'**
  String get desktopShellSuTooltip;

  /// No description provided for @desktopShellRunTooltip.
  ///
  /// In zh, this message translates to:
  /// **'执行命令'**
  String get desktopShellRunTooltip;

  /// No description provided for @desktopShellStatusNoDevice.
  ///
  /// In zh, this message translates to:
  /// **'未连接设备，无法执行命令'**
  String get desktopShellStatusNoDevice;

  /// No description provided for @desktopShellDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'与设备的连接已断开'**
  String get desktopShellDisconnected;

  /// No description provided for @desktopShellSessionClosed.
  ///
  /// In zh, this message translates to:
  /// **'会话已结束'**
  String get desktopShellSessionClosed;

  /// No description provided for @desktopConsoleLogs.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get desktopConsoleLogs;

  /// No description provided for @desktopConsoleTerminal.
  ///
  /// In zh, this message translates to:
  /// **'终端'**
  String get desktopConsoleTerminal;

  /// No description provided for @desktopStatusNoDevice.
  ///
  /// In zh, this message translates to:
  /// **'未连接设备'**
  String get desktopStatusNoDevice;

  /// No description provided for @desktopStatusQuickConnect.
  ///
  /// In zh, this message translates to:
  /// **'刷新并自动连接'**
  String get desktopStatusQuickConnect;

  /// No description provided for @desktopStatusConnecting.
  ///
  /// In zh, this message translates to:
  /// **'连接中…'**
  String get desktopStatusConnecting;

  /// No description provided for @desktopStatusDeviceInfo.
  ///
  /// In zh, this message translates to:
  /// **'API {api} · {abi}'**
  String desktopStatusDeviceInfo(String api, String abi);

  /// 应用副标题
  ///
  /// In zh, this message translates to:
  /// **'基于 Xposed Frida 的跨平台Hook调试工具'**
  String get appSubtitle;

  /// 首页标题
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get home;

  /// 项目
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get project;

  /// 仓库
  ///
  /// In zh, this message translates to:
  /// **'仓库'**
  String get repository;

  /// 最新标签
  ///
  /// In zh, this message translates to:
  /// **'最新'**
  String get news;

  /// 收藏标签
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get star;

  /// 仓库 Token 登录账号信息标题
  ///
  /// In zh, this message translates to:
  /// **'账号信息'**
  String get repositoryAccountInfo;

  /// 仓库 Token 登录标题
  ///
  /// In zh, this message translates to:
  /// **'Token 登录'**
  String get repositoryTokenLogin;

  /// 仓库更换 Token 按钮
  ///
  /// In zh, this message translates to:
  /// **'更换 Token'**
  String get repositoryReplaceToken;

  /// 仓库 Token 输入框提示
  ///
  /// In zh, this message translates to:
  /// **'请输入 Token'**
  String get repositoryTokenHint;

  /// 仓库 Token 为空提示
  ///
  /// In zh, this message translates to:
  /// **'Token 不能为空'**
  String get repositoryTokenEmpty;

  /// 仓库 Token 登录确认按钮
  ///
  /// In zh, this message translates to:
  /// **'验证并登录'**
  String get repositoryVerifyAndLogin;

  /// 仓库 Token 登录成功提示
  ///
  /// In zh, this message translates to:
  /// **'Token 登录成功'**
  String get repositoryTokenLoginSuccess;

  /// 仓库 Token 登录失败提示
  ///
  /// In zh, this message translates to:
  /// **'Token 无效或已失效'**
  String get repositoryTokenInvalid;

  /// 仓库未命名用户占位
  ///
  /// In zh, this message translates to:
  /// **'未命名用户'**
  String get repositoryUnnamedUser;

  /// 仓库用户 MXID 标签
  ///
  /// In zh, this message translates to:
  /// **'MXID'**
  String get repositoryMxid;

  /// 仓库用户 VIP 标签
  ///
  /// In zh, this message translates to:
  /// **'VIP'**
  String get repositoryVip;

  /// 仓库用户 VIP 已开通状态
  ///
  /// In zh, this message translates to:
  /// **'已开通'**
  String get repositoryVipActive;

  /// 仓库用户 VIP 未开通状态
  ///
  /// In zh, this message translates to:
  /// **'未开通'**
  String get repositoryVipInactive;

  /// 仓库收藏页未登录提示标题
  ///
  /// In zh, this message translates to:
  /// **'请先登录'**
  String get repositoryFavoriteLoginRequired;

  /// 仓库收藏页未登录提示说明
  ///
  /// In zh, this message translates to:
  /// **'登录后才能查看收藏内容'**
  String get repositoryFavoriteLoginHint;

  /// 设置页面
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// 语言设置
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// 主题设置
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get theme;

  /// 浅色主题
  ///
  /// In zh, this message translates to:
  /// **'浅色主题'**
  String get lightTheme;

  /// 深色主题
  ///
  /// In zh, this message translates to:
  /// **'深色主题'**
  String get darkTheme;

  /// 中文
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get chinese;

  /// 英文
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get english;

  /// 确认按钮
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirm;

  /// 取消按钮
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// 保存按钮
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// 删除按钮
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// 编辑按钮
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get edit;

  /// 添加按钮
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get add;

  /// 刷新按钮
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refresh;

  /// 搜索
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get search;

  /// 加载提示
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// 成功提示
  ///
  /// In zh, this message translates to:
  /// **'成功'**
  String get success;

  /// 错误提示
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get error;

  /// 警告提示
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get warning;

  /// 信息提示
  ///
  /// In zh, this message translates to:
  /// **'信息'**
  String get info;

  /// Hook状态
  ///
  /// In zh, this message translates to:
  /// **'Hook 状态'**
  String get hookStatus;

  /// Hook已启用
  ///
  /// In zh, this message translates to:
  /// **'Hook 已启用'**
  String get hookEnabled;

  /// Hook未启用
  ///
  /// In zh, this message translates to:
  /// **'Hook 未启用'**
  String get hookDisabled;

  /// 模块信息
  ///
  /// In zh, this message translates to:
  /// **'模块信息'**
  String get moduleInfo;

  /// 版本号
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get version;

  /// 关于页面
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get about;

  /// 免责声明入口标题
  ///
  /// In zh, this message translates to:
  /// **'免责声明'**
  String get disclaimer;

  /// 免责声明入口副标题
  ///
  /// In zh, this message translates to:
  /// **'合法用途、AI 输出与责任说明'**
  String get disclaimerSubtitle;

  /// 免责声明弹窗导语
  ///
  /// In zh, this message translates to:
  /// **'以下内容提取自项目 README，继续使用本项目即视为已阅读并同意本声明。'**
  String get disclaimerDialogIntro;

  /// 免责声明合法用途标题
  ///
  /// In zh, this message translates to:
  /// **'合法用途'**
  String get disclaimerLegalTitle;

  /// 免责声明合法用途正文
  ///
  /// In zh, this message translates to:
  /// **'本项目为开源技术研究工具，仅用于软件调试、程序分析、内存机制学习、开发测试及授权环境研究等合法用途。作者公开本项目旨在促进技术交流与学习，不针对任何特定游戏、平台、软件或在线服务，不提供作弊、绕过保护或违规使用指导。'**
  String get disclaimerLegalBody;

  /// 免责声明禁止用途标题
  ///
  /// In zh, this message translates to:
  /// **'禁止用途'**
  String get disclaimerProhibitedTitle;

  /// 免责声明禁止用途正文
  ///
  /// In zh, this message translates to:
  /// **'严禁用于网络游戏作弊、外挂制作、自动化违规操作、干扰服务器或客户端正常运行、未经授权修改第三方程序数据、破坏公平竞争环境，或任何违反法律法规及平台规则的用途。'**
  String get disclaimerProhibitedBody;

  /// 免责声明责任归属标题
  ///
  /// In zh, this message translates to:
  /// **'责任归属'**
  String get disclaimerResponsibilityTitle;

  /// 免责声明责任归属正文
  ///
  /// In zh, this message translates to:
  /// **'使用者应自行确保使用行为符合所在地法律法规及相关服务条款。因使用、传播、二次开发本项目产生的任何直接或间接后果，由使用者自行承担，与作者无关。'**
  String get disclaimerResponsibilityBody;

  /// 免责声明 AI 功能标题
  ///
  /// In zh, this message translates to:
  /// **'AI 功能说明'**
  String get disclaimerAiTitle;

  /// 免责声明 AI 功能正文
  ///
  /// In zh, this message translates to:
  /// **'内置 AI 功能仅作为通用智能辅助模块，用于数据分析、内容解释、结果筛选、信息整理、操作指引及学习研究等场景。AI 输出可能存在误差、遗漏或不适用于特定场景，仅供参考；用户应自行判断并承担最终使用责任。'**
  String get disclaimerAiBody;

  /// 社区分组标题
  ///
  /// In zh, this message translates to:
  /// **'社区'**
  String get community;

  /// 官方社区说明
  ///
  /// In zh, this message translates to:
  /// **'获取教程与社区支持'**
  String get officialCommunity;

  /// 论坛
  ///
  /// In zh, this message translates to:
  /// **'论坛'**
  String get forum;

  /// 进入沐雪 AI 按钮
  ///
  /// In zh, this message translates to:
  /// **'进入沐雪 AI'**
  String get visitForum;

  /// 加入 Discord 按钮
  ///
  /// In zh, this message translates to:
  /// **'加入 Discord'**
  String get joinDiscord;

  /// 加入 QQ 群按钮
  ///
  /// In zh, this message translates to:
  /// **'加入 QQ 群'**
  String get joinQQGroup;

  /// 靶场按钮
  ///
  /// In zh, this message translates to:
  /// **'靶场'**
  String get targetRange;

  /// 关注作者分组标题
  ///
  /// In zh, this message translates to:
  /// **'关注作者'**
  String get followAuthor;

  /// 作者平台入口
  ///
  /// In zh, this message translates to:
  /// **'获取教程'**
  String get creatorPlatforms;

  /// 查看更多平台
  ///
  /// In zh, this message translates to:
  /// **'查看更多平台'**
  String get morePlatforms;

  /// 404页面标题
  ///
  /// In zh, this message translates to:
  /// **'页面未找到: {error}'**
  String pageNotFound(String error);

  /// 返回首页按钮
  ///
  /// In zh, this message translates to:
  /// **'返回首页'**
  String get backToHome;

  /// 重试按钮
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// 加载失败提示
  ///
  /// In zh, this message translates to:
  /// **'加载失败，请重试'**
  String get loadFailedMessage;

  /// 已激活状态
  ///
  /// In zh, this message translates to:
  /// **'已激活'**
  String get activated;

  /// 未激活状态
  ///
  /// In zh, this message translates to:
  /// **'未激活'**
  String get notActivated;

  /// Frida 局部状态
  ///
  /// In zh, this message translates to:
  /// **'局部'**
  String get fridaPartial;

  /// Frida 全局状态
  ///
  /// In zh, this message translates to:
  /// **'全局'**
  String get fridaGlobal;

  /// 未知状态
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get fridaUnknown;

  /// Frida 未安装简短状态
  ///
  /// In zh, this message translates to:
  /// **'未安装'**
  String get fridaNotInstalledShort;

  /// Frida 初始化异常状态
  ///
  /// In zh, this message translates to:
  /// **'初始化异常'**
  String get fridaInitAbnormal;

  /// Frida 启用状态
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get fridaStatusEnabled;

  /// Frida 禁用状态
  ///
  /// In zh, this message translates to:
  /// **'已禁用'**
  String get fridaStatusDisabled;

  /// Frida 目标关闭状态
  ///
  /// In zh, this message translates to:
  /// **'目标关闭'**
  String get fridaTargetDisabled;

  /// Frida 已生效状态
  ///
  /// In zh, this message translates to:
  /// **'已生效'**
  String get fridaEffective;

  /// Zygisk Frida 模块未安装提示
  ///
  /// In zh, this message translates to:
  /// **'Zygisk Frida 模块未安装'**
  String get zygiskFridaModuleNotInstalled;

  /// No description provided for @systemVersion.
  ///
  /// In zh, this message translates to:
  /// **'系统版本'**
  String get systemVersion;

  /// No description provided for @sdkVersion.
  ///
  /// In zh, this message translates to:
  /// **'SDK版本'**
  String get sdkVersion;

  /// No description provided for @deviceModel.
  ///
  /// In zh, this message translates to:
  /// **'设备型号'**
  String get deviceModel;

  /// No description provided for @systemStorage.
  ///
  /// In zh, this message translates to:
  /// **'系统存储'**
  String get systemStorage;

  /// No description provided for @cpuArchitecture.
  ///
  /// In zh, this message translates to:
  /// **'CPU架构'**
  String get cpuArchitecture;

  /// No description provided for @frameworkPackageName.
  ///
  /// In zh, this message translates to:
  /// **'框架包名'**
  String get frameworkPackageName;

  /// No description provided for @copy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// No description provided for @selectAll.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get selectAll;

  /// No description provided for @cut.
  ///
  /// In zh, this message translates to:
  /// **'剪切'**
  String get cut;

  /// No description provided for @paste.
  ///
  /// In zh, this message translates to:
  /// **'粘贴'**
  String get paste;

  /// No description provided for @comment.
  ///
  /// In zh, this message translates to:
  /// **'注释'**
  String get comment;

  /// No description provided for @codeCopied.
  ///
  /// In zh, this message translates to:
  /// **'代码已复制到剪贴板'**
  String get codeCopied;

  /// No description provided for @totalStorage.
  ///
  /// In zh, this message translates to:
  /// **'总存'**
  String get totalStorage;

  /// No description provided for @available.
  ///
  /// In zh, this message translates to:
  /// **'可用'**
  String get available;

  /// No description provided for @softwareIcon.
  ///
  /// In zh, this message translates to:
  /// **'软件图标'**
  String get softwareIcon;

  /// No description provided for @needRootPermission.
  ///
  /// In zh, this message translates to:
  /// **'你必须授予Root权限'**
  String get needRootPermission;

  /// No description provided for @pleaseActivateXposed.
  ///
  /// In zh, this message translates to:
  /// **'请先激活Xposed,随意勾选一个模块即可'**
  String get pleaseActivateXposed;

  /// No description provided for @initFrida.
  ///
  /// In zh, this message translates to:
  /// **'初始化Frida'**
  String get initFrida;

  /// No description provided for @homeTitleAI.
  ///
  /// In zh, this message translates to:
  /// **'AI'**
  String get homeTitleAI;

  /// No description provided for @homeTitleRoot.
  ///
  /// In zh, this message translates to:
  /// **'Root'**
  String get homeTitleRoot;

  /// No description provided for @homeTitleXposed.
  ///
  /// In zh, this message translates to:
  /// **'Xposed'**
  String get homeTitleXposed;

  /// No description provided for @homeTitleFrida.
  ///
  /// In zh, this message translates to:
  /// **'Frida'**
  String get homeTitleFrida;

  /// No description provided for @themeColor.
  ///
  /// In zh, this message translates to:
  /// **'主题配色'**
  String get themeColor;

  /// No description provided for @selectThemeColor.
  ///
  /// In zh, this message translates to:
  /// **'选择皮肤颜色'**
  String get selectThemeColor;

  /// No description provided for @aiConfig.
  ///
  /// In zh, this message translates to:
  /// **'AI 配置'**
  String get aiConfig;

  /// No description provided for @aiConfigTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 设置'**
  String get aiConfigTitle;

  /// No description provided for @aiBaseUrl.
  ///
  /// In zh, this message translates to:
  /// **'API 地址'**
  String get aiBaseUrl;

  /// No description provided for @aiBaseUrlHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入 API 地址'**
  String get aiBaseUrlHint;

  /// No description provided for @aiApiKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入 API Key'**
  String get aiApiKeyHint;

  /// No description provided for @aiMaxTokens.
  ///
  /// In zh, this message translates to:
  /// **'最大 Token'**
  String get aiMaxTokens;

  /// No description provided for @aiMaxTokensHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入最大 Token 数量'**
  String get aiMaxTokensHint;

  /// No description provided for @aiModelName.
  ///
  /// In zh, this message translates to:
  /// **'模型名称'**
  String get aiModelName;

  /// No description provided for @aiModelNameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入模型名称'**
  String get aiModelNameHint;

  /// No description provided for @aiTemperature.
  ///
  /// In zh, this message translates to:
  /// **'温度 (Temperature)'**
  String get aiTemperature;

  /// No description provided for @aiMemoryRounds.
  ///
  /// In zh, this message translates to:
  /// **'对话记忆轮数'**
  String get aiMemoryRounds;

  /// No description provided for @cannotBeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'{field}不能为空'**
  String cannotBeEmpty(Object field);

  /// No description provided for @saveSuccess.
  ///
  /// In zh, this message translates to:
  /// **'保存成功'**
  String get saveSuccess;

  /// No description provided for @test.
  ///
  /// In zh, this message translates to:
  /// **'测试'**
  String get test;

  /// No description provided for @selectApp.
  ///
  /// In zh, this message translates to:
  /// **'选择应用'**
  String get selectApp;

  /// No description provided for @showSystemApps.
  ///
  /// In zh, this message translates to:
  /// **'显示系统应用'**
  String get showSystemApps;

  /// No description provided for @searchAppsPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'全局搜索应用名称或包名...'**
  String get searchAppsPlaceholder;

  /// No description provided for @loadedCount.
  ///
  /// In zh, this message translates to:
  /// **'加载: {loaded} / 符合: {total}'**
  String loadedCount(int loaded, int total);

  /// No description provided for @systemAppLabel.
  ///
  /// In zh, this message translates to:
  /// **'系统'**
  String get systemAppLabel;

  /// No description provided for @alreadySelected.
  ///
  /// In zh, this message translates to:
  /// **'已选择: {name}'**
  String alreadySelected(Object name);

  /// No description provided for @notice.
  ///
  /// In zh, this message translates to:
  /// **'公告'**
  String get notice;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本'**
  String get updateAvailableTitle;

  /// No description provided for @updateContentTitle.
  ///
  /// In zh, this message translates to:
  /// **'更新内容'**
  String get updateContentTitle;

  /// No description provided for @updateNow.
  ///
  /// In zh, this message translates to:
  /// **'立即更新'**
  String get updateNow;

  /// No description provided for @updateContentFallback.
  ///
  /// In zh, this message translates to:
  /// **'• 修复已知问题\n• 优化用户体验\n• 提升应用性能'**
  String get updateContentFallback;

  /// No description provided for @noRelatedApps.
  ///
  /// In zh, this message translates to:
  /// **'没有找到相关应用'**
  String get noRelatedApps;

  /// No description provided for @projectListEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无项目，去首页创建一个吧'**
  String get projectListEmpty;

  /// No description provided for @projectLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败: {error}'**
  String projectLoadFailed(Object error);

  /// No description provided for @confirmDelete.
  ///
  /// In zh, this message translates to:
  /// **'确认删除?'**
  String get confirmDelete;

  /// No description provided for @xposedProject.
  ///
  /// In zh, this message translates to:
  /// **'Xposed 项目'**
  String get xposedProject;

  /// No description provided for @fridaProject.
  ///
  /// In zh, this message translates to:
  /// **'Frida 项目'**
  String get fridaProject;

  /// No description provided for @quickFunctions.
  ///
  /// In zh, this message translates to:
  /// **'快捷功能'**
  String get quickFunctions;

  /// No description provided for @aiReverse.
  ///
  /// In zh, this message translates to:
  /// **'AI 逆向'**
  String get aiReverse;

  /// No description provided for @qfPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'快捷功能'**
  String get qfPageTitle;

  /// No description provided for @qfSectionBasic.
  ///
  /// In zh, this message translates to:
  /// **'基础功能'**
  String get qfSectionBasic;

  /// No description provided for @qfSectionEnv.
  ///
  /// In zh, this message translates to:
  /// **'环境功能'**
  String get qfSectionEnv;

  /// No description provided for @qfSectionCrypto.
  ///
  /// In zh, this message translates to:
  /// **'加密分析'**
  String get qfSectionCrypto;

  /// No description provided for @qfRemoveDialogs.
  ///
  /// In zh, this message translates to:
  /// **'去除弹窗'**
  String get qfRemoveDialogs;

  /// No description provided for @qfRemoveScreenshotDetection.
  ///
  /// In zh, this message translates to:
  /// **'去除截屏/录屏检测'**
  String get qfRemoveScreenshotDetection;

  /// No description provided for @qfRemoveCaptureDetection.
  ///
  /// In zh, this message translates to:
  /// **'去除抓包检测'**
  String get qfRemoveCaptureDetection;

  /// No description provided for @qfInjectTip.
  ///
  /// In zh, this message translates to:
  /// **'注入提示'**
  String get qfInjectTip;

  /// No description provided for @qfModifiedVersion.
  ///
  /// In zh, this message translates to:
  /// **'去除更新'**
  String get qfModifiedVersion;

  /// No description provided for @qfHideXposed.
  ///
  /// In zh, this message translates to:
  /// **'隐藏 Xposed'**
  String get qfHideXposed;

  /// No description provided for @qfHideRoot.
  ///
  /// In zh, this message translates to:
  /// **'隐藏 Root'**
  String get qfHideRoot;

  /// No description provided for @qfHideApps.
  ///
  /// In zh, this message translates to:
  /// **'隐藏应用列表'**
  String get qfHideApps;

  /// No description provided for @qfAlgorithmicTracking.
  ///
  /// In zh, this message translates to:
  /// **'算法追踪'**
  String get qfAlgorithmicTracking;

  /// No description provided for @keywordManagement.
  ///
  /// In zh, this message translates to:
  /// **'关键词管理'**
  String get keywordManagement;

  /// No description provided for @addKeyword.
  ///
  /// In zh, this message translates to:
  /// **'添加关键词'**
  String get addKeyword;

  /// No description provided for @keywordPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'输入关键词...'**
  String get keywordPlaceholder;

  /// No description provided for @noKeywords.
  ///
  /// In zh, this message translates to:
  /// **'暂无关键词'**
  String get noKeywords;

  /// No description provided for @noData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get noData;

  /// No description provided for @encrypt.
  ///
  /// In zh, this message translates to:
  /// **'加密'**
  String get encrypt;

  /// No description provided for @decrypt.
  ///
  /// In zh, this message translates to:
  /// **'解密'**
  String get decrypt;

  /// No description provided for @detailInfo.
  ///
  /// In zh, this message translates to:
  /// **'详情信息'**
  String get detailInfo;

  /// No description provided for @inputLabel.
  ///
  /// In zh, this message translates to:
  /// **'输入'**
  String get inputLabel;

  /// No description provided for @outputLabel.
  ///
  /// In zh, this message translates to:
  /// **'输出'**
  String get outputLabel;

  /// No description provided for @algorithmLabel.
  ///
  /// In zh, this message translates to:
  /// **'算法'**
  String get algorithmLabel;

  /// No description provided for @keyLabel.
  ///
  /// In zh, this message translates to:
  /// **'密钥'**
  String get keyLabel;

  /// No description provided for @ivLabel.
  ///
  /// In zh, this message translates to:
  /// **'IV 向量'**
  String get ivLabel;

  /// No description provided for @stackLabel.
  ///
  /// In zh, this message translates to:
  /// **'方法堆栈'**
  String get stackLabel;

  /// No description provided for @plaintextLabel.
  ///
  /// In zh, this message translates to:
  /// **'明文'**
  String get plaintextLabel;

  /// No description provided for @hexLabel.
  ///
  /// In zh, this message translates to:
  /// **'HEX'**
  String get hexLabel;

  /// No description provided for @base64Label.
  ///
  /// In zh, this message translates to:
  /// **'Base64'**
  String get base64Label;

  /// No description provided for @fingerprintLabel.
  ///
  /// In zh, this message translates to:
  /// **'指纹'**
  String get fingerprintLabel;

  /// No description provided for @clear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clear;

  /// No description provided for @clearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要清空所有算法追踪日志吗？此操作不可恢复。'**
  String get clearConfirm;

  /// No description provided for @searchPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'搜索算法、内容或堆栈...'**
  String get searchPlaceholder;

  /// No description provided for @visualRulesTab.
  ///
  /// In zh, this message translates to:
  /// **'可视化规则 (Visual)'**
  String get visualRulesTab;

  /// No description provided for @codeSourceTab.
  ///
  /// In zh, this message translates to:
  /// **'底层源码 (Code)'**
  String get codeSourceTab;

  /// No description provided for @noVisualRules.
  ///
  /// In zh, this message translates to:
  /// **'暂无可视化规则'**
  String get noVisualRules;

  /// No description provided for @addRuleBtn.
  ///
  /// In zh, this message translates to:
  /// **'添加新拦截规则'**
  String get addRuleBtn;

  /// No description provided for @ruleConfig.
  ///
  /// In zh, this message translates to:
  /// **'拦截配置项'**
  String get ruleConfig;

  /// No description provided for @targetFingerprint.
  ///
  /// In zh, this message translates to:
  /// **'目标指纹 (Fingerprint)'**
  String get targetFingerprint;

  /// No description provided for @interceptDirection.
  ///
  /// In zh, this message translates to:
  /// **'拦截方向 (Direction)'**
  String get interceptDirection;

  /// No description provided for @directionInput.
  ///
  /// In zh, this message translates to:
  /// **'加密前 (Input)'**
  String get directionInput;

  /// No description provided for @directionOutput.
  ///
  /// In zh, this message translates to:
  /// **'解密后 (Output)'**
  String get directionOutput;

  /// No description provided for @specifyAlgorithm.
  ///
  /// In zh, this message translates to:
  /// **'指定算法 (可选)'**
  String get specifyAlgorithm;

  /// No description provided for @anyAlgorithm.
  ///
  /// In zh, this message translates to:
  /// **'全部算法 (Any)'**
  String get anyAlgorithm;

  /// No description provided for @replaceData.
  ///
  /// In zh, this message translates to:
  /// **'替换为 (明文)'**
  String get replaceData;

  /// No description provided for @replaceDataHint.
  ///
  /// In zh, this message translates to:
  /// **'填入你期望篡改的数据...'**
  String get replaceDataHint;

  /// No description provided for @aiNotActivated.
  ///
  /// In zh, this message translates to:
  /// **'AI未激活，请先配置AI大模型'**
  String get aiNotActivated;

  /// No description provided for @aiSwitchSession.
  ///
  /// In zh, this message translates to:
  /// **'切换会话'**
  String get aiSwitchSession;

  /// No description provided for @aiNewSession.
  ///
  /// In zh, this message translates to:
  /// **'新建会话'**
  String get aiNewSession;

  /// No description provided for @aiSessionName.
  ///
  /// In zh, this message translates to:
  /// **'会话名称'**
  String get aiSessionName;

  /// No description provided for @aiSessionNameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入会话名称...'**
  String get aiSessionNameHint;

  /// No description provided for @aiDeleteHistory.
  ///
  /// In zh, this message translates to:
  /// **'清除历史'**
  String get aiDeleteHistory;

  /// No description provided for @aiDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认删除'**
  String get aiDeleteConfirmTitle;

  /// No description provided for @aiDeleteConfirmContent.
  ///
  /// In zh, this message translates to:
  /// **'这将永久删除该应用的所有聊天记录，确定吗？'**
  String get aiDeleteConfirmContent;

  /// No description provided for @aiIdentifying.
  ///
  /// In zh, this message translates to:
  /// **'正在识别...'**
  String get aiIdentifying;

  /// No description provided for @aiGetInfo.
  ///
  /// In zh, this message translates to:
  /// **'正在获取信息...'**
  String get aiGetInfo;

  /// No description provided for @aiChatInputHint.
  ///
  /// In zh, this message translates to:
  /// **'有问题尽管问我...'**
  String get aiChatInputHint;

  /// No description provided for @aiReverseSessionInitializingHint.
  ///
  /// In zh, this message translates to:
  /// **'逆向会话初始化中…'**
  String get aiReverseSessionInitializingHint;

  /// No description provided for @aiReverseSessionInitFailedHint.
  ///
  /// In zh, this message translates to:
  /// **'逆向会话初始化失败，当前不可发送'**
  String get aiReverseSessionInitFailedHint;

  /// No description provided for @aiReverseSessionInitializingBanner.
  ///
  /// In zh, this message translates to:
  /// **'逆向会话初始化中，完成前将阻止发送。'**
  String get aiReverseSessionInitializingBanner;

  /// No description provided for @aiReverseSessionInitFailedBanner.
  ///
  /// In zh, this message translates to:
  /// **'逆向会话初始化失败，当前不可发送。'**
  String get aiReverseSessionInitFailedBanner;

  /// No description provided for @aiStopGeneration.
  ///
  /// In zh, this message translates to:
  /// **'停止生成'**
  String get aiStopGeneration;

  /// No description provided for @aiCompressContext.
  ///
  /// In zh, this message translates to:
  /// **'压缩上下文'**
  String get aiCompressContext;

  /// No description provided for @aiContext.
  ///
  /// In zh, this message translates to:
  /// **'上下文'**
  String get aiContext;

  /// No description provided for @aiContextTitle.
  ///
  /// In zh, this message translates to:
  /// **'上下文'**
  String get aiContextTitle;

  /// No description provided for @aiContextBudget.
  ///
  /// In zh, this message translates to:
  /// **'上下文预算'**
  String get aiContextBudget;

  /// No description provided for @aiContextUsage.
  ///
  /// In zh, this message translates to:
  /// **'占用率'**
  String get aiContextUsage;

  /// No description provided for @aiContextMemoryEntries.
  ///
  /// In zh, this message translates to:
  /// **'记忆条目'**
  String get aiContextMemoryEntries;

  /// No description provided for @aiContextHighWatermark.
  ///
  /// In zh, this message translates to:
  /// **'高水位'**
  String get aiContextHighWatermark;

  /// No description provided for @aiContextHighWatermarkReached.
  ///
  /// In zh, this message translates to:
  /// **'已触发'**
  String get aiContextHighWatermarkReached;

  /// No description provided for @aiContextHighWatermarkNotReached.
  ///
  /// In zh, this message translates to:
  /// **'未触发'**
  String get aiContextHighWatermarkNotReached;

  /// No description provided for @aiContextHighWatermarkAlert.
  ///
  /// In zh, this message translates to:
  /// **'上下文接近容量上限，已自动压缩历史摘要'**
  String get aiContextHighWatermarkAlert;

  /// No description provided for @aiContextRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩余预算'**
  String get aiContextRemaining;

  /// No description provided for @aiContextLayers.
  ///
  /// In zh, this message translates to:
  /// **'装配层'**
  String get aiContextLayers;

  /// No description provided for @aiContextRecentRounds.
  ///
  /// In zh, this message translates to:
  /// **'最近原始轮次'**
  String get aiContextRecentRounds;

  /// No description provided for @aiContextCheckpoint.
  ///
  /// In zh, this message translates to:
  /// **'最近检查点'**
  String get aiContextCheckpoint;

  /// No description provided for @aiContextNoCheckpoint.
  ///
  /// In zh, this message translates to:
  /// **'暂无检查点'**
  String get aiContextNoCheckpoint;

  /// No description provided for @aiContextCheckpointTime.
  ///
  /// In zh, this message translates to:
  /// **'更新时间'**
  String get aiContextCheckpointTime;

  /// No description provided for @aiContextCheckpointPrompt.
  ///
  /// In zh, this message translates to:
  /// **'最近用户输入'**
  String get aiContextCheckpointPrompt;

  /// No description provided for @aiContextCheckpointMode.
  ///
  /// In zh, this message translates to:
  /// **'恢复模式'**
  String get aiContextCheckpointMode;

  /// No description provided for @aiContextLastError.
  ///
  /// In zh, this message translates to:
  /// **'最近错误'**
  String get aiContextLastError;

  /// No description provided for @aiContextNoError.
  ///
  /// In zh, this message translates to:
  /// **'暂无错误'**
  String get aiContextNoError;

  /// No description provided for @aiContextMigration.
  ///
  /// In zh, this message translates to:
  /// **'会话迁移'**
  String get aiContextMigration;

  /// No description provided for @aiContextMigrationDone.
  ///
  /// In zh, this message translates to:
  /// **'已从旧会话迁移'**
  String get aiContextMigrationDone;

  /// No description provided for @aiContextMigrationNone.
  ///
  /// In zh, this message translates to:
  /// **'当前会话已使用新结构'**
  String get aiContextMigrationNone;

  /// No description provided for @aiContextCompression.
  ///
  /// In zh, this message translates to:
  /// **'压缩状态'**
  String get aiContextCompression;

  /// No description provided for @aiContextCompactReasonBudget.
  ///
  /// In zh, this message translates to:
  /// **'达到预算上限'**
  String get aiContextCompactReasonBudget;

  /// No description provided for @aiContextCompactReasonManual.
  ///
  /// In zh, this message translates to:
  /// **'手动压缩'**
  String get aiContextCompactReasonManual;

  /// No description provided for @aiContextCompactReasonNone.
  ///
  /// In zh, this message translates to:
  /// **'未触发压缩'**
  String get aiContextCompactReasonNone;

  /// No description provided for @aiContextToolTrace.
  ///
  /// In zh, this message translates to:
  /// **'工具轨迹'**
  String get aiContextToolTrace;

  /// No description provided for @aiContextToolTracePending.
  ///
  /// In zh, this message translates to:
  /// **'存在未完成工具阶段'**
  String get aiContextToolTracePending;

  /// No description provided for @aiContextToolTraceClear.
  ///
  /// In zh, this message translates to:
  /// **'工具链完整'**
  String get aiContextToolTraceClear;

  /// No description provided for @aiContextMemory.
  ///
  /// In zh, this message translates to:
  /// **'结构化摘要'**
  String get aiContextMemory;

  /// No description provided for @aiContextGoals.
  ///
  /// In zh, this message translates to:
  /// **'用户目标'**
  String get aiContextGoals;

  /// No description provided for @aiContextFacts.
  ///
  /// In zh, this message translates to:
  /// **'已确认事实'**
  String get aiContextFacts;

  /// No description provided for @aiContextHypotheses.
  ///
  /// In zh, this message translates to:
  /// **'未确认假设'**
  String get aiContextHypotheses;

  /// No description provided for @aiContextFindings.
  ///
  /// In zh, this message translates to:
  /// **'工具发现'**
  String get aiContextFindings;

  /// No description provided for @aiContextTaskCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前步骤'**
  String get aiContextTaskCurrent;

  /// No description provided for @aiContextTaskNext.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get aiContextTaskNext;

  /// No description provided for @aiContextTaskBlockers.
  ///
  /// In zh, this message translates to:
  /// **'阻塞/错误'**
  String get aiContextTaskBlockers;

  /// No description provided for @aiViewSummary.
  ///
  /// In zh, this message translates to:
  /// **'查看摘要'**
  String get aiViewSummary;

  /// No description provided for @aiSummaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'会话摘要'**
  String get aiSummaryTitle;

  /// No description provided for @aiSummaryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前还没有可展示的摘要内容'**
  String get aiSummaryEmpty;

  /// No description provided for @aiContextCompressed.
  ///
  /// In zh, this message translates to:
  /// **'已压缩上下文'**
  String get aiContextCompressed;

  /// No description provided for @aiContextAlreadyCompact.
  ///
  /// In zh, this message translates to:
  /// **'当前上下文已经较精简'**
  String get aiContextAlreadyCompact;

  /// No description provided for @aiRetryLastTurn.
  ///
  /// In zh, this message translates to:
  /// **'重试上一轮'**
  String get aiRetryLastTurn;

  /// No description provided for @aiRetryInitialization.
  ///
  /// In zh, this message translates to:
  /// **'重试初始化'**
  String get aiRetryInitialization;

  /// No description provided for @aiContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get aiContinue;

  /// No description provided for @aiResumeToolPhase.
  ///
  /// In zh, this message translates to:
  /// **'恢复工具阶段'**
  String get aiResumeToolPhase;

  /// No description provided for @aiRecoveryModeRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试上一轮'**
  String get aiRecoveryModeRetry;

  /// No description provided for @aiRecoveryModeContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续生成'**
  String get aiRecoveryModeContinue;

  /// No description provided for @aiRecoveryModeTool.
  ///
  /// In zh, this message translates to:
  /// **'恢复工具阶段'**
  String get aiRecoveryModeTool;

  /// No description provided for @aiUnavailableToSend.
  ///
  /// In zh, this message translates to:
  /// **'不可发送'**
  String get aiUnavailableToSend;

  /// No description provided for @aiReverseTabChat.
  ///
  /// In zh, this message translates to:
  /// **'对话'**
  String get aiReverseTabChat;

  /// No description provided for @aiReverseTabAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'分析'**
  String get aiReverseTabAnalysis;

  /// No description provided for @aiReverseOpenAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'APK目录'**
  String get aiReverseOpenAnalysis;

  /// No description provided for @aiReverseBackToChat.
  ///
  /// In zh, this message translates to:
  /// **'返回对话'**
  String get aiReverseBackToChat;

  /// No description provided for @aiAssistantTitle.
  ///
  /// In zh, this message translates to:
  /// **'我是你的 AI 逆向助手'**
  String get aiAssistantTitle;

  /// No description provided for @aiAssistantSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'您可以询问清单分析、加固检测等专业问题'**
  String get aiAssistantSubtitle;

  /// No description provided for @aiMessageSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'消息发送失败，请检查网络或配置'**
  String get aiMessageSendFailed;

  /// No description provided for @aiCodeCopied.
  ///
  /// In zh, this message translates to:
  /// **'代码已复制到剪贴板'**
  String get aiCodeCopied;

  /// No description provided for @aiOneClickCopy.
  ///
  /// In zh, this message translates to:
  /// **'一键复制'**
  String get aiOneClickCopy;

  /// No description provided for @aiBubbleActionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'气泡操作'**
  String get aiBubbleActionsTitle;

  /// No description provided for @aiBubbleCopyCurrent.
  ///
  /// In zh, this message translates to:
  /// **'复制当前内容'**
  String get aiBubbleCopyCurrent;

  /// No description provided for @aiBubbleSelectText.
  ///
  /// In zh, this message translates to:
  /// **'选择文本'**
  String get aiBubbleSelectText;

  /// No description provided for @aiBubbleUserTextTitle.
  ///
  /// In zh, this message translates to:
  /// **'用户消息'**
  String get aiBubbleUserTextTitle;

  /// No description provided for @aiBubbleAssistantTextTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 回复'**
  String get aiBubbleAssistantTextTitle;

  /// No description provided for @aiBubbleThinkingTitle.
  ///
  /// In zh, this message translates to:
  /// **'思考过程'**
  String get aiBubbleThinkingTitle;

  /// No description provided for @aiBubbleAnswerTitle.
  ///
  /// In zh, this message translates to:
  /// **'回答内容'**
  String get aiBubbleAnswerTitle;

  /// No description provided for @aiTestConnecting.
  ///
  /// In zh, this message translates to:
  /// **'正在测试连接...'**
  String get aiTestConnecting;

  /// No description provided for @aiTestSuccess.
  ///
  /// In zh, this message translates to:
  /// **'测试成功！收到回复: \n{result}'**
  String aiTestSuccess(Object result);

  /// No description provided for @aiTestFailed.
  ///
  /// In zh, this message translates to:
  /// **'测试失败: {error}'**
  String aiTestFailed(Object error);

  /// No description provided for @aiSavingAndTesting.
  ///
  /// In zh, this message translates to:
  /// **'正在保存并测试连通性...'**
  String get aiSavingAndTesting;

  /// No description provided for @aiSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'配置保存失败（连接测试未通过）: \n{error}'**
  String aiSaveFailed(Object error);

  /// No description provided for @aiShowMoreMessages.
  ///
  /// In zh, this message translates to:
  /// **'显示更早的消息 ({count})'**
  String aiShowMoreMessages(Object count);

  /// No description provided for @aiSearchInConversation.
  ///
  /// In zh, this message translates to:
  /// **'搜索当前会话'**
  String get aiSearchInConversation;

  /// No description provided for @aiSearchMessagesHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索消息内容...'**
  String get aiSearchMessagesHint;

  /// No description provided for @aiSearchNoResults.
  ///
  /// In zh, this message translates to:
  /// **'没有找到匹配的消息'**
  String get aiSearchNoResults;

  /// No description provided for @aiSearchResultCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条匹配'**
  String aiSearchResultCount(int count);

  /// No description provided for @aiSearchRoleUser.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get aiSearchRoleUser;

  /// No description provided for @aiSearchRoleAssistant.
  ///
  /// In zh, this message translates to:
  /// **'AI'**
  String get aiSearchRoleAssistant;

  /// No description provided for @aiSearchRoleSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统'**
  String get aiSearchRoleSystem;

  /// No description provided for @aiSearchRoleTool.
  ///
  /// In zh, this message translates to:
  /// **'工具'**
  String get aiSearchRoleTool;

  /// No description provided for @aiSearchMessageNotFound.
  ///
  /// In zh, this message translates to:
  /// **'该消息不在当前已加载的会话中'**
  String get aiSearchMessageNotFound;

  /// No description provided for @aiToolUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知工具: {toolName}'**
  String aiToolUnknown(String toolName);

  /// No description provided for @aiToolCallFailed.
  ///
  /// In zh, this message translates to:
  /// **'工具调用失败，请发送关键词\"继续\"重试'**
  String get aiToolCallFailed;

  /// No description provided for @aiToolCalling.
  ///
  /// In zh, this message translates to:
  /// **'正在调用工具...'**
  String get aiToolCalling;

  /// No description provided for @aiToolReading.
  ///
  /// In zh, this message translates to:
  /// **'正在读取 {toolName}...'**
  String aiToolReading(String toolName);

  /// No description provided for @aiToolNameManifest.
  ///
  /// In zh, this message translates to:
  /// **'清单'**
  String get aiToolNameManifest;

  /// No description provided for @aiToolNameDecompile.
  ///
  /// In zh, this message translates to:
  /// **'反编译'**
  String get aiToolNameDecompile;

  /// No description provided for @aiToolNameSmali.
  ///
  /// In zh, this message translates to:
  /// **'Smali'**
  String get aiToolNameSmali;

  /// No description provided for @aiToolNameSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get aiToolNameSearch;

  /// No description provided for @aiToolNamePackages.
  ///
  /// In zh, this message translates to:
  /// **'包信息'**
  String get aiToolNamePackages;

  /// No description provided for @aiToolNameClasses.
  ///
  /// In zh, this message translates to:
  /// **'类信息'**
  String get aiToolNameClasses;

  /// No description provided for @aiContinueKeyword.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get aiContinueKeyword;

  /// No description provided for @projectCreate.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get projectCreate;

  /// No description provided for @projectCreated.
  ///
  /// In zh, this message translates to:
  /// **'项目已创建: {name}'**
  String projectCreated(Object name);

  /// No description provided for @projectName.
  ///
  /// In zh, this message translates to:
  /// **'项目名称'**
  String get projectName;

  /// No description provided for @projectNameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入项目名称'**
  String get projectNameHint;

  /// No description provided for @projectType.
  ///
  /// In zh, this message translates to:
  /// **'项目类型'**
  String get projectType;

  /// No description provided for @newProject.
  ///
  /// In zh, this message translates to:
  /// **'创建项目'**
  String get newProject;

  /// No description provided for @visualType.
  ///
  /// In zh, this message translates to:
  /// **'可视化'**
  String get visualType;

  /// No description provided for @traditionalType.
  ///
  /// In zh, this message translates to:
  /// **'传统'**
  String get traditionalType;

  /// No description provided for @xposedScripts.
  ///
  /// In zh, this message translates to:
  /// **'Xposed 脚本列表'**
  String get xposedScripts;

  /// No description provided for @projectNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'项目名称不能为空'**
  String get projectNameEmpty;

  /// No description provided for @formatCode.
  ///
  /// In zh, this message translates to:
  /// **'格式化代码'**
  String get formatCode;

  /// No description provided for @find.
  ///
  /// In zh, this message translates to:
  /// **'查找'**
  String get find;

  /// No description provided for @replace.
  ///
  /// In zh, this message translates to:
  /// **'替换'**
  String get replace;

  /// No description provided for @replaceWith.
  ///
  /// In zh, this message translates to:
  /// **'替换为...'**
  String get replaceWith;

  /// No description provided for @matchCase.
  ///
  /// In zh, this message translates to:
  /// **'区分大小写'**
  String get matchCase;

  /// No description provided for @regex.
  ///
  /// In zh, this message translates to:
  /// **'正则表达式'**
  String get regex;

  /// No description provided for @prevMatch.
  ///
  /// In zh, this message translates to:
  /// **'上一个'**
  String get prevMatch;

  /// No description provided for @nextMatch.
  ///
  /// In zh, this message translates to:
  /// **'下一个'**
  String get nextMatch;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @replaceAll.
  ///
  /// In zh, this message translates to:
  /// **'全部替换'**
  String get replaceAll;

  /// No description provided for @searchCode.
  ///
  /// In zh, this message translates to:
  /// **'搜索代码...'**
  String get searchCode;

  /// No description provided for @toggleReplace.
  ///
  /// In zh, this message translates to:
  /// **'切换替换模式'**
  String get toggleReplace;

  /// No description provided for @aiConfigList.
  ///
  /// In zh, this message translates to:
  /// **'配置列表'**
  String get aiConfigList;

  /// No description provided for @aiConfigNew.
  ///
  /// In zh, this message translates to:
  /// **'新建'**
  String get aiConfigNew;

  /// No description provided for @aiConfigCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前'**
  String get aiConfigCurrent;

  /// No description provided for @aiConfigEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无配置，请填写下方表单保存'**
  String get aiConfigEmpty;

  /// No description provided for @aiConfigEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑配置'**
  String get aiConfigEditTitle;

  /// No description provided for @aiConfigNewTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建配置'**
  String get aiConfigNewTitle;

  /// No description provided for @aiConfigName.
  ///
  /// In zh, this message translates to:
  /// **'配置名称'**
  String get aiConfigName;

  /// No description provided for @aiConfigNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：OpenAI GPT-4'**
  String get aiConfigNameHint;

  /// No description provided for @aiConfigSwitch.
  ///
  /// In zh, this message translates to:
  /// **'切换到此配置'**
  String get aiConfigSwitch;

  /// No description provided for @aiConfigDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除配置'**
  String get aiConfigDelete;

  /// No description provided for @aiConfigDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认删除 \'{name}\' 配置？'**
  String aiConfigDeleteConfirm(String name);

  /// No description provided for @aiApiType.
  ///
  /// In zh, this message translates to:
  /// **'API 类型'**
  String get aiApiType;

  /// No description provided for @aiApiTypeOpenAI.
  ///
  /// In zh, this message translates to:
  /// **'OpenAI'**
  String get aiApiTypeOpenAI;

  /// No description provided for @aiApiTypeOpenAIResponses.
  ///
  /// In zh, this message translates to:
  /// **'OpenAI Responses'**
  String get aiApiTypeOpenAIResponses;

  /// No description provided for @aiApiTypeAnthropic.
  ///
  /// In zh, this message translates to:
  /// **'Anthropic Claude'**
  String get aiApiTypeAnthropic;

  /// No description provided for @aiTutorial.
  ///
  /// In zh, this message translates to:
  /// **'教程'**
  String get aiTutorial;

  /// No description provided for @aiBuiltinConfigName.
  ///
  /// In zh, this message translates to:
  /// **'沐雪接口'**
  String get aiBuiltinConfigName;

  /// No description provided for @aiBuiltinUseConfig.
  ///
  /// In zh, this message translates to:
  /// **'使用沐雪接口'**
  String get aiBuiltinUseConfig;

  /// No description provided for @aiBuiltinSwitching.
  ///
  /// In zh, this message translates to:
  /// **'正在切换到沐雪内置接口'**
  String get aiBuiltinSwitching;

  /// No description provided for @aiBuyCardSecret.
  ///
  /// In zh, this message translates to:
  /// **'购买卡密'**
  String get aiBuyCardSecret;

  /// No description provided for @aiApiKeyConfigured.
  ///
  /// In zh, this message translates to:
  /// **'API Key 已配置'**
  String get aiApiKeyConfigured;

  /// No description provided for @aiApiKeyNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'API Key 未配置'**
  String get aiApiKeyNotConfigured;

  /// No description provided for @aiCurrentStatus.
  ///
  /// In zh, this message translates to:
  /// **'当前状态：{status}'**
  String aiCurrentStatus(String status);

  /// No description provided for @aiCurrentInterface.
  ///
  /// In zh, this message translates to:
  /// **'当前接口：{name}'**
  String aiCurrentInterface(String name);

  /// No description provided for @terminal.
  ///
  /// In zh, this message translates to:
  /// **'控制台'**
  String get terminal;

  /// No description provided for @terminalFilterHint.
  ///
  /// In zh, this message translates to:
  /// **'二次过滤...'**
  String get terminalFilterHint;

  /// No description provided for @autoScroll.
  ///
  /// In zh, this message translates to:
  /// **'自动滚屏'**
  String get autoScroll;

  /// No description provided for @clearPanel.
  ///
  /// In zh, this message translates to:
  /// **'清空视图'**
  String get clearPanel;

  /// No description provided for @consoleClearViewTooltip.
  ///
  /// In zh, this message translates to:
  /// **'仅清空当前视图，已持久化的日志不受影响'**
  String get consoleClearViewTooltip;

  /// No description provided for @noLogs.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get noLogs;

  /// No description provided for @noLogsFiltered.
  ///
  /// In zh, this message translates to:
  /// **'过滤后无匹配'**
  String get noLogsFiltered;

  /// No description provided for @logcatFullscreen.
  ///
  /// In zh, this message translates to:
  /// **'全屏'**
  String get logcatFullscreen;

  /// No description provided for @consoleSourceSession.
  ///
  /// In zh, this message translates to:
  /// **'会话'**
  String get consoleSourceSession;

  /// No description provided for @consoleSourceFrida.
  ///
  /// In zh, this message translates to:
  /// **'Frida'**
  String get consoleSourceFrida;

  /// No description provided for @consoleSourceXposed.
  ///
  /// In zh, this message translates to:
  /// **'Xposed'**
  String get consoleSourceXposed;

  /// No description provided for @consoleSourceApp.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get consoleSourceApp;

  /// No description provided for @consoleSourceCore.
  ///
  /// In zh, this message translates to:
  /// **'核心'**
  String get consoleSourceCore;

  /// No description provided for @consoleSourceSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统'**
  String get consoleSourceSystem;

  /// No description provided for @consoleLevelDebug.
  ///
  /// In zh, this message translates to:
  /// **'调试'**
  String get consoleLevelDebug;

  /// No description provided for @consoleLevelInfo.
  ///
  /// In zh, this message translates to:
  /// **'信息'**
  String get consoleLevelInfo;

  /// No description provided for @consoleLevelWarn.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get consoleLevelWarn;

  /// No description provided for @consoleLevelError.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get consoleLevelError;

  /// No description provided for @consoleAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get consoleAll;

  /// No description provided for @consoleHistory.
  ///
  /// In zh, this message translates to:
  /// **'持久化脚本日志'**
  String get consoleHistory;

  /// No description provided for @consolePauseOutput.
  ///
  /// In zh, this message translates to:
  /// **'暂停输出'**
  String get consolePauseOutput;

  /// No description provided for @consoleResumeOutput.
  ///
  /// In zh, this message translates to:
  /// **'继续输出'**
  String get consoleResumeOutput;

  /// No description provided for @consoleActions.
  ///
  /// In zh, this message translates to:
  /// **'控制台操作'**
  String get consoleActions;

  /// No description provided for @consoleCopyVisible.
  ///
  /// In zh, this message translates to:
  /// **'复制可见日志'**
  String get consoleCopyVisible;

  /// No description provided for @consoleExportVisible.
  ///
  /// In zh, this message translates to:
  /// **'导出可见日志'**
  String get consoleExportVisible;

  /// No description provided for @consoleCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制 {count} 条日志'**
  String consoleCopied(Object count);

  /// No description provided for @consoleCopiedTruncated.
  ///
  /// In zh, this message translates to:
  /// **'日志过多，已复制最近 {count} 条（共 {total} 条），完整内容请用导出'**
  String consoleCopiedTruncated(Object count, Object total);

  /// No description provided for @consoleRegexSearch.
  ///
  /// In zh, this message translates to:
  /// **'正则检索'**
  String get consoleRegexSearch;

  /// No description provided for @consoleCaseSensitive.
  ///
  /// In zh, this message translates to:
  /// **'区分大小写'**
  String get consoleCaseSensitive;

  /// No description provided for @consoleExpandStack.
  ///
  /// In zh, this message translates to:
  /// **'展开堆栈'**
  String get consoleExpandStack;

  /// No description provided for @consoleCollapseStack.
  ///
  /// In zh, this message translates to:
  /// **'收起堆栈'**
  String get consoleCollapseStack;

  /// No description provided for @consoleExportDialogTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出控制台日志'**
  String get consoleExportDialogTitle;

  /// No description provided for @consoleNoHistory.
  ///
  /// In zh, this message translates to:
  /// **'暂无持久化脚本日志'**
  String get consoleNoHistory;

  /// No description provided for @consoleLiveBelow.
  ///
  /// In zh, this message translates to:
  /// **'以下为实时输出'**
  String get consoleLiveBelow;

  /// No description provided for @consoleLoadOlder.
  ///
  /// In zh, this message translates to:
  /// **'加载更早日志'**
  String get consoleLoadOlder;

  /// No description provided for @consoleLogCopied.
  ///
  /// In zh, this message translates to:
  /// **'日志已复制'**
  String get consoleLogCopied;

  /// No description provided for @consoleDeleteHistory.
  ///
  /// In zh, this message translates to:
  /// **'删除该会话历史日志'**
  String get consoleDeleteHistory;

  /// No description provided for @consoleDeleteHistoryConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除历史日志？'**
  String get consoleDeleteHistoryConfirmTitle;

  /// No description provided for @consoleDeleteHistoryConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'将永久删除当前会话已持久化的脚本日志，该操作不可撤销。'**
  String get consoleDeleteHistoryConfirmMessage;

  /// No description provided for @consoleDeleteHistoryDone.
  ///
  /// In zh, this message translates to:
  /// **'已删除该会话的历史日志'**
  String get consoleDeleteHistoryDone;

  /// No description provided for @consoleDeleteHistoryUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前会话没有关联的持久化记录'**
  String get consoleDeleteHistoryUnavailable;

  /// No description provided for @apiManual.
  ///
  /// In zh, this message translates to:
  /// **'手册'**
  String get apiManual;

  /// No description provided for @aiApiManualTitle.
  ///
  /// In zh, this message translates to:
  /// **'API AI 助手'**
  String get aiApiManualTitle;

  /// No description provided for @aiApiManualSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'向我提问 JsxposedX API 用法'**
  String get aiApiManualSubtitle;

  /// No description provided for @visualEditorTab.
  ///
  /// In zh, this message translates to:
  /// **'可视化'**
  String get visualEditorTab;

  /// No description provided for @codeEditorTab.
  ///
  /// In zh, this message translates to:
  /// **'代码'**
  String get codeEditorTab;

  /// No description provided for @addBlock.
  ///
  /// In zh, this message translates to:
  /// **'添加 Block'**
  String get addBlock;

  /// No description provided for @noBlocks.
  ///
  /// In zh, this message translates to:
  /// **'暂无 Hook Block'**
  String get noBlocks;

  /// No description provided for @noBlocksHint.
  ///
  /// In zh, this message translates to:
  /// **'点击下方按钮添加第一个 Block'**
  String get noBlocksHint;

  /// No description provided for @blockHookMethod.
  ///
  /// In zh, this message translates to:
  /// **'Hook 方法'**
  String get blockHookMethod;

  /// No description provided for @blockHookMethodDesc.
  ///
  /// In zh, this message translates to:
  /// **'Hook 一个方法，支持 before/after/replace 回调'**
  String get blockHookMethodDesc;

  /// No description provided for @blockHookConstructor.
  ///
  /// In zh, this message translates to:
  /// **'Hook 构造函数'**
  String get blockHookConstructor;

  /// No description provided for @blockHookConstructorDesc.
  ///
  /// In zh, this message translates to:
  /// **'Hook 一个类的构造函数'**
  String get blockHookConstructorDesc;

  /// No description provided for @blockReturnConst.
  ///
  /// In zh, this message translates to:
  /// **'返回常量'**
  String get blockReturnConst;

  /// No description provided for @blockReturnConstDesc.
  ///
  /// In zh, this message translates to:
  /// **'强制方法返回一个固定值'**
  String get blockReturnConstDesc;

  /// No description provided for @blockLogParams.
  ///
  /// In zh, this message translates to:
  /// **'打印参数'**
  String get blockLogParams;

  /// No description provided for @blockLogParamsDesc.
  ///
  /// In zh, this message translates to:
  /// **'打印方法的所有参数和返回值'**
  String get blockLogParamsDesc;

  /// No description provided for @blockSetField.
  ///
  /// In zh, this message translates to:
  /// **'修改字段'**
  String get blockSetField;

  /// No description provided for @blockSetFieldDesc.
  ///
  /// In zh, this message translates to:
  /// **'修改字段值（静态或实例）'**
  String get blockSetFieldDesc;

  /// No description provided for @blockCustomCode.
  ///
  /// In zh, this message translates to:
  /// **'自定义代码'**
  String get blockCustomCode;

  /// No description provided for @blockCustomCodeDesc.
  ///
  /// In zh, this message translates to:
  /// **'编写自由 JavaScript 代码'**
  String get blockCustomCodeDesc;

  /// No description provided for @blockClassName.
  ///
  /// In zh, this message translates to:
  /// **'类名'**
  String get blockClassName;

  /// No description provided for @blockClassNameHint.
  ///
  /// In zh, this message translates to:
  /// **'如 com.example.MyClass'**
  String get blockClassNameHint;

  /// No description provided for @blockMethodName.
  ///
  /// In zh, this message translates to:
  /// **'方法名'**
  String get blockMethodName;

  /// No description provided for @blockMethodNameHint.
  ///
  /// In zh, this message translates to:
  /// **'如 login'**
  String get blockMethodNameHint;

  /// No description provided for @blockParamTypes.
  ///
  /// In zh, this message translates to:
  /// **'参数类型'**
  String get blockParamTypes;

  /// No description provided for @blockParamTypesHint.
  ///
  /// In zh, this message translates to:
  /// **'逗号分隔，如 int, java.lang.String, boolean'**
  String get blockParamTypesHint;

  /// No description provided for @blockTiming.
  ///
  /// In zh, this message translates to:
  /// **'时机'**
  String get blockTiming;

  /// No description provided for @blockTimingBefore.
  ///
  /// In zh, this message translates to:
  /// **'之前'**
  String get blockTimingBefore;

  /// No description provided for @blockTimingAfter.
  ///
  /// In zh, this message translates to:
  /// **'之后'**
  String get blockTimingAfter;

  /// No description provided for @blockTimingReplace.
  ///
  /// In zh, this message translates to:
  /// **'替换'**
  String get blockTimingReplace;

  /// No description provided for @blockConstValue.
  ///
  /// In zh, this message translates to:
  /// **'返回值'**
  String get blockConstValue;

  /// No description provided for @blockConstValueHint.
  ///
  /// In zh, this message translates to:
  /// **'如 true'**
  String get blockConstValueHint;

  /// No description provided for @blockConstType.
  ///
  /// In zh, this message translates to:
  /// **'值类型'**
  String get blockConstType;

  /// No description provided for @blockFieldName.
  ///
  /// In zh, this message translates to:
  /// **'字段名'**
  String get blockFieldName;

  /// No description provided for @blockFieldNameHint.
  ///
  /// In zh, this message translates to:
  /// **'如 isVip'**
  String get blockFieldNameHint;

  /// No description provided for @blockFieldValue.
  ///
  /// In zh, this message translates to:
  /// **'字段值'**
  String get blockFieldValue;

  /// No description provided for @blockFieldValueHint.
  ///
  /// In zh, this message translates to:
  /// **'如 true'**
  String get blockFieldValueHint;

  /// No description provided for @blockIsStaticField.
  ///
  /// In zh, this message translates to:
  /// **'静态字段'**
  String get blockIsStaticField;

  /// No description provided for @blockCustomJs.
  ///
  /// In zh, this message translates to:
  /// **'JavaScript 代码'**
  String get blockCustomJs;

  /// No description provided for @blockCustomJsHint.
  ///
  /// In zh, this message translates to:
  /// **'Jx.log(\"hello\");'**
  String get blockCustomJsHint;

  /// No description provided for @blockSelectType.
  ///
  /// In zh, this message translates to:
  /// **'选择 Block 类型'**
  String get blockSelectType;

  /// No description provided for @blockHookBefore.
  ///
  /// In zh, this message translates to:
  /// **'Hook Before'**
  String get blockHookBefore;

  /// No description provided for @blockHookAfter.
  ///
  /// In zh, this message translates to:
  /// **'Hook After'**
  String get blockHookAfter;

  /// No description provided for @blockHookReplace.
  ///
  /// In zh, this message translates to:
  /// **'Hook Replace'**
  String get blockHookReplace;

  /// No description provided for @blockBeforeConstructor.
  ///
  /// In zh, this message translates to:
  /// **'构造前'**
  String get blockBeforeConstructor;

  /// No description provided for @blockAfterConstructor.
  ///
  /// In zh, this message translates to:
  /// **'构造后'**
  String get blockAfterConstructor;

  /// No description provided for @blockLog.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get blockLog;

  /// No description provided for @blockLogException.
  ///
  /// In zh, this message translates to:
  /// **'异常日志'**
  String get blockLogException;

  /// No description provided for @blockConsoleLog.
  ///
  /// In zh, this message translates to:
  /// **'Console 日志'**
  String get blockConsoleLog;

  /// No description provided for @blockStackTrace.
  ///
  /// In zh, this message translates to:
  /// **'调用栈'**
  String get blockStackTrace;

  /// No description provided for @blockGetField.
  ///
  /// In zh, this message translates to:
  /// **'读取字段'**
  String get blockGetField;

  /// No description provided for @blockGetInt.
  ///
  /// In zh, this message translates to:
  /// **'读取 Int'**
  String get blockGetInt;

  /// No description provided for @blockSetInt.
  ///
  /// In zh, this message translates to:
  /// **'设置 Int'**
  String get blockSetInt;

  /// No description provided for @blockGetBool.
  ///
  /// In zh, this message translates to:
  /// **'读取 Bool'**
  String get blockGetBool;

  /// No description provided for @blockSetBool.
  ///
  /// In zh, this message translates to:
  /// **'设置 Bool'**
  String get blockSetBool;

  /// No description provided for @blockGetArg.
  ///
  /// In zh, this message translates to:
  /// **'获取参数'**
  String get blockGetArg;

  /// No description provided for @blockSetArg.
  ///
  /// In zh, this message translates to:
  /// **'修改参数'**
  String get blockSetArg;

  /// No description provided for @blockGetResult.
  ///
  /// In zh, this message translates to:
  /// **'获取返回值'**
  String get blockGetResult;

  /// No description provided for @blockSetResult.
  ///
  /// In zh, this message translates to:
  /// **'修改返回值'**
  String get blockSetResult;

  /// No description provided for @blockCallMethod.
  ///
  /// In zh, this message translates to:
  /// **'调用方法'**
  String get blockCallMethod;

  /// No description provided for @blockCallStatic.
  ///
  /// In zh, this message translates to:
  /// **'调用静态方法'**
  String get blockCallStatic;

  /// No description provided for @blockNewInstance.
  ///
  /// In zh, this message translates to:
  /// **'创建实例'**
  String get blockNewInstance;

  /// No description provided for @blockIf.
  ///
  /// In zh, this message translates to:
  /// **'条件判断'**
  String get blockIf;

  /// No description provided for @blockForLoop.
  ///
  /// In zh, this message translates to:
  /// **'循环'**
  String get blockForLoop;

  /// No description provided for @blockVarAssign.
  ///
  /// In zh, this message translates to:
  /// **'变量赋值'**
  String get blockVarAssign;

  /// No description provided for @blockToast.
  ///
  /// In zh, this message translates to:
  /// **'Toast 提示'**
  String get blockToast;

  /// No description provided for @blockGetApplication.
  ///
  /// In zh, this message translates to:
  /// **'获取 Application'**
  String get blockGetApplication;

  /// No description provided for @blockGetPackageName.
  ///
  /// In zh, this message translates to:
  /// **'获取包名'**
  String get blockGetPackageName;

  /// No description provided for @blockGetSharedPrefs.
  ///
  /// In zh, this message translates to:
  /// **'获取 SharedPrefs'**
  String get blockGetSharedPrefs;

  /// No description provided for @blockGetPrefString.
  ///
  /// In zh, this message translates to:
  /// **'读取 Pref 字符串'**
  String get blockGetPrefString;

  /// No description provided for @blockGetBuild.
  ///
  /// In zh, this message translates to:
  /// **'获取 Build 信息'**
  String get blockGetBuild;

  /// No description provided for @blockStartActivity.
  ///
  /// In zh, this message translates to:
  /// **'启动 Activity'**
  String get blockStartActivity;

  /// No description provided for @blockFindClass.
  ///
  /// In zh, this message translates to:
  /// **'查找类'**
  String get blockFindClass;

  /// No description provided for @blockMessage.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get blockMessage;

  /// No description provided for @blockMessageHint.
  ///
  /// In zh, this message translates to:
  /// **'日志内容'**
  String get blockMessageHint;

  /// No description provided for @blockTag.
  ///
  /// In zh, this message translates to:
  /// **'标签'**
  String get blockTag;

  /// No description provided for @blockTagHint.
  ///
  /// In zh, this message translates to:
  /// **'如 Net.request'**
  String get blockTagHint;

  /// No description provided for @blockValue.
  ///
  /// In zh, this message translates to:
  /// **'值'**
  String get blockValue;

  /// No description provided for @blockValueHint.
  ///
  /// In zh, this message translates to:
  /// **'如 true'**
  String get blockValueHint;

  /// No description provided for @blockIndex.
  ///
  /// In zh, this message translates to:
  /// **'索引'**
  String get blockIndex;

  /// No description provided for @blockIndexHint.
  ///
  /// In zh, this message translates to:
  /// **'如 0'**
  String get blockIndexHint;

  /// No description provided for @blockVarName.
  ///
  /// In zh, this message translates to:
  /// **'变量名'**
  String get blockVarName;

  /// No description provided for @blockVarNameHint.
  ///
  /// In zh, this message translates to:
  /// **'如 result'**
  String get blockVarNameHint;

  /// No description provided for @blockArgs.
  ///
  /// In zh, this message translates to:
  /// **'参数'**
  String get blockArgs;

  /// No description provided for @blockArgsHint.
  ///
  /// In zh, this message translates to:
  /// **'逗号分隔，如 arg0, \"hello\", 123'**
  String get blockArgsHint;

  /// No description provided for @blockCondition.
  ///
  /// In zh, this message translates to:
  /// **'条件'**
  String get blockCondition;

  /// No description provided for @blockConditionHint.
  ///
  /// In zh, this message translates to:
  /// **'如 x > 0'**
  String get blockConditionHint;

  /// No description provided for @blockFrom.
  ///
  /// In zh, this message translates to:
  /// **'起始'**
  String get blockFrom;

  /// No description provided for @blockFromHint.
  ///
  /// In zh, this message translates to:
  /// **'如 0'**
  String get blockFromHint;

  /// No description provided for @blockTo.
  ///
  /// In zh, this message translates to:
  /// **'结束'**
  String get blockTo;

  /// No description provided for @blockToHint.
  ///
  /// In zh, this message translates to:
  /// **'如 10'**
  String get blockToHint;

  /// No description provided for @blockConstTypeHint.
  ///
  /// In zh, this message translates to:
  /// **'选择类型'**
  String get blockConstTypeHint;

  /// No description provided for @blockPrefsName.
  ///
  /// In zh, this message translates to:
  /// **'Prefs 名'**
  String get blockPrefsName;

  /// No description provided for @blockPrefsNameHint.
  ///
  /// In zh, this message translates to:
  /// **'如 app_config'**
  String get blockPrefsNameHint;

  /// No description provided for @blockPrefKey.
  ///
  /// In zh, this message translates to:
  /// **'Key'**
  String get blockPrefKey;

  /// No description provided for @blockPrefKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'如 token'**
  String get blockPrefKeyHint;

  /// No description provided for @blockSlotBody.
  ///
  /// In zh, this message translates to:
  /// **'执行体'**
  String get blockSlotBody;

  /// No description provided for @blockSlotBefore.
  ///
  /// In zh, this message translates to:
  /// **'之前'**
  String get blockSlotBefore;

  /// No description provided for @blockSlotAfter.
  ///
  /// In zh, this message translates to:
  /// **'之后'**
  String get blockSlotAfter;

  /// No description provided for @blockSlotThen.
  ///
  /// In zh, this message translates to:
  /// **'满足条件'**
  String get blockSlotThen;

  /// No description provided for @blockSlotElse.
  ///
  /// In zh, this message translates to:
  /// **'否则'**
  String get blockSlotElse;

  /// No description provided for @blockConsoleWarn.
  ///
  /// In zh, this message translates to:
  /// **'Console 警告'**
  String get blockConsoleWarn;

  /// No description provided for @blockConsoleError.
  ///
  /// In zh, this message translates to:
  /// **'Console 错误'**
  String get blockConsoleError;

  /// No description provided for @blockGetClassName.
  ///
  /// In zh, this message translates to:
  /// **'获取类名'**
  String get blockGetClassName;

  /// No description provided for @blockCallMethodTyped.
  ///
  /// In zh, this message translates to:
  /// **'调用方法 (指定类型)'**
  String get blockCallMethodTyped;

  /// No description provided for @blockCallStaticAuto.
  ///
  /// In zh, this message translates to:
  /// **'调用静态方法 (自动推断)'**
  String get blockCallStaticAuto;

  /// No description provided for @blockNewInstanceTyped.
  ///
  /// In zh, this message translates to:
  /// **'创建实例 (指定类型)'**
  String get blockNewInstanceTyped;

  /// No description provided for @blockGetPrefInt.
  ///
  /// In zh, this message translates to:
  /// **'读取 Pref 整数'**
  String get blockGetPrefInt;

  /// No description provided for @blockGetPrefBool.
  ///
  /// In zh, this message translates to:
  /// **'读取 Pref 布尔'**
  String get blockGetPrefBool;

  /// No description provided for @blockGetSystemProp.
  ///
  /// In zh, this message translates to:
  /// **'获取系统属性'**
  String get blockGetSystemProp;

  /// No description provided for @blockLoadClass.
  ///
  /// In zh, this message translates to:
  /// **'加载类'**
  String get blockLoadClass;

  /// No description provided for @blockHookAllMethods.
  ///
  /// In zh, this message translates to:
  /// **'Hook 所有重载'**
  String get blockHookAllMethods;

  /// No description provided for @blockHookAllConstructors.
  ///
  /// In zh, this message translates to:
  /// **'Hook 所有构造'**
  String get blockHookAllConstructors;

  /// No description provided for @blockUnhook.
  ///
  /// In zh, this message translates to:
  /// **'移除 Hook'**
  String get blockUnhook;

  /// No description provided for @blockGetLong.
  ///
  /// In zh, this message translates to:
  /// **'读取 Long'**
  String get blockGetLong;

  /// No description provided for @blockSetLong.
  ///
  /// In zh, this message translates to:
  /// **'设置 Long'**
  String get blockSetLong;

  /// No description provided for @blockGetFloat.
  ///
  /// In zh, this message translates to:
  /// **'读取 Float'**
  String get blockGetFloat;

  /// No description provided for @blockSetFloat.
  ///
  /// In zh, this message translates to:
  /// **'设置 Float'**
  String get blockSetFloat;

  /// No description provided for @blockGetDouble.
  ///
  /// In zh, this message translates to:
  /// **'读取 Double'**
  String get blockGetDouble;

  /// No description provided for @blockSetDouble.
  ///
  /// In zh, this message translates to:
  /// **'设置 Double'**
  String get blockSetDouble;

  /// No description provided for @blockGetThrowable.
  ///
  /// In zh, this message translates to:
  /// **'获取异常'**
  String get blockGetThrowable;

  /// No description provided for @blockSetThrowable.
  ///
  /// In zh, this message translates to:
  /// **'设置异常'**
  String get blockSetThrowable;

  /// No description provided for @blockGetMethods.
  ///
  /// In zh, this message translates to:
  /// **'获取方法列表'**
  String get blockGetMethods;

  /// No description provided for @blockGetFields.
  ///
  /// In zh, this message translates to:
  /// **'获取字段列表'**
  String get blockGetFields;

  /// No description provided for @blockInstanceOf.
  ///
  /// In zh, this message translates to:
  /// **'类型检查'**
  String get blockInstanceOf;

  /// No description provided for @blockSetExtra.
  ///
  /// In zh, this message translates to:
  /// **'设置附加数据'**
  String get blockSetExtra;

  /// No description provided for @blockGetExtra.
  ///
  /// In zh, this message translates to:
  /// **'获取附加数据'**
  String get blockGetExtra;

  /// No description provided for @pickVariable.
  ///
  /// In zh, this message translates to:
  /// **'选择变量'**
  String get pickVariable;

  /// No description provided for @contextVariables.
  ///
  /// In zh, this message translates to:
  /// **'上下文变量'**
  String get contextVariables;

  /// No description provided for @userVariables.
  ///
  /// In zh, this message translates to:
  /// **'用户变量'**
  String get userVariables;

  /// No description provided for @noVariablesAvailable.
  ///
  /// In zh, this message translates to:
  /// **'暂无可用变量'**
  String get noVariablesAvailable;

  /// No description provided for @collapseAll.
  ///
  /// In zh, this message translates to:
  /// **'全部折叠'**
  String get collapseAll;

  /// No description provided for @expandAll.
  ///
  /// In zh, this message translates to:
  /// **'全部展开'**
  String get expandAll;

  /// No description provided for @importScript.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get importScript;

  /// No description provided for @selectScriptType.
  ///
  /// In zh, this message translates to:
  /// **'选择脚本类型'**
  String get selectScriptType;

  /// No description provided for @traditionalScriptDesc.
  ///
  /// In zh, this message translates to:
  /// **'传统Hook脚本'**
  String get traditionalScriptDesc;

  /// No description provided for @visualScriptDesc.
  ///
  /// In zh, this message translates to:
  /// **'可视化脚本'**
  String get visualScriptDesc;

  /// No description provided for @saveScript.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get saveScript;

  /// No description provided for @exportScript.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get exportScript;

  /// No description provided for @scriptSaved.
  ///
  /// In zh, this message translates to:
  /// **'脚本已保存'**
  String get scriptSaved;

  /// No description provided for @scriptExported.
  ///
  /// In zh, this message translates to:
  /// **'脚本已导出'**
  String get scriptExported;

  /// No description provided for @reservedScriptFileName.
  ///
  /// In zh, this message translates to:
  /// **'内部保留文件名，请更换文件名'**
  String get reservedScriptFileName;

  /// AI 气泡保存脚本成功提示
  ///
  /// In zh, this message translates to:
  /// **'已保存到 {target}: {name}'**
  String aiScriptSavedTo(String target, String name);

  /// 运行脚本按钮
  ///
  /// In zh, this message translates to:
  /// **'运行'**
  String get runScript;

  /// AI 脚本运行成功提示
  ///
  /// In zh, this message translates to:
  /// **'已启用 {target} 脚本: {name}'**
  String aiScriptRunning(String target, String name);

  /// 导出会话按钮
  ///
  /// In zh, this message translates to:
  /// **'导出会话'**
  String get exportConversation;

  /// 导出会话中的提示
  ///
  /// In zh, this message translates to:
  /// **'正在导出会话...'**
  String get exportingConversation;

  /// 会话导出成功提示
  ///
  /// In zh, this message translates to:
  /// **'会话已导出到 {path}'**
  String conversationExported(String path);

  /// 导出失败提示
  ///
  /// In zh, this message translates to:
  /// **'导出失败: {error}'**
  String exportFailed(String error);

  /// 导出格式标签
  ///
  /// In zh, this message translates to:
  /// **'导出格式'**
  String get exportFormat;

  /// 导出选项标签
  ///
  /// In zh, this message translates to:
  /// **'导出选项'**
  String get exportOptions;

  /// 包含工具调用选项
  ///
  /// In zh, this message translates to:
  /// **'包含工具调用'**
  String get includeToolCalls;

  /// 包含工具调用描述
  ///
  /// In zh, this message translates to:
  /// **'导出 AI 调用的工具和参数'**
  String get includeToolCallsDesc;

  /// 包含思考过程选项
  ///
  /// In zh, this message translates to:
  /// **'包含思考过程'**
  String get includeThinking;

  /// 包含思考过程描述
  ///
  /// In zh, this message translates to:
  /// **'导出 AI 的推理和思考内容'**
  String get includeThinkingDesc;

  /// 预览按钮
  ///
  /// In zh, this message translates to:
  /// **'预览'**
  String get preview;

  /// 预览截断提示
  ///
  /// In zh, this message translates to:
  /// **'预览内容已截断'**
  String get previewTruncated;

  /// 复制到剪贴板按钮
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copyToClipboard;

  /// 复制成功提示
  ///
  /// In zh, this message translates to:
  /// **'已复制到剪贴板'**
  String get copiedToClipboard;

  /// 分享按钮
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get share;

  /// 会话导出标题
  ///
  /// In zh, this message translates to:
  /// **'会话导出'**
  String get conversationExport;

  /// 导出到文件按钮
  ///
  /// In zh, this message translates to:
  /// **'保存文件'**
  String get exportToFile;

  /// AI 气泡保存脚本失败提示
  ///
  /// In zh, this message translates to:
  /// **'保存失败: {error}'**
  String aiScriptSaveFailed(String error);

  /// No description provided for @manifestBasicInfo.
  ///
  /// In zh, this message translates to:
  /// **'基本信息'**
  String get manifestBasicInfo;

  /// No description provided for @manifestPackage.
  ///
  /// In zh, this message translates to:
  /// **'包名'**
  String get manifestPackage;

  /// No description provided for @manifestMinSdk.
  ///
  /// In zh, this message translates to:
  /// **'最低 SDK'**
  String get manifestMinSdk;

  /// No description provided for @manifestTargetSdk.
  ///
  /// In zh, this message translates to:
  /// **'目标 SDK'**
  String get manifestTargetSdk;

  /// No description provided for @manifestDebuggable.
  ///
  /// In zh, this message translates to:
  /// **'可调试'**
  String get manifestDebuggable;

  /// No description provided for @manifestAllowBackup.
  ///
  /// In zh, this message translates to:
  /// **'允许备份'**
  String get manifestAllowBackup;

  /// No description provided for @manifestPermissions.
  ///
  /// In zh, this message translates to:
  /// **'权限 ({count})'**
  String manifestPermissions(int count);

  /// No description provided for @manifestNoPermissions.
  ///
  /// In zh, this message translates to:
  /// **'无权限'**
  String get manifestNoPermissions;

  /// No description provided for @manifestActivities.
  ///
  /// In zh, this message translates to:
  /// **'Activity'**
  String get manifestActivities;

  /// No description provided for @manifestServices.
  ///
  /// In zh, this message translates to:
  /// **'Service'**
  String get manifestServices;

  /// No description provided for @manifestReceivers.
  ///
  /// In zh, this message translates to:
  /// **'Receiver'**
  String get manifestReceivers;

  /// No description provided for @manifestProviders.
  ///
  /// In zh, this message translates to:
  /// **'Provider'**
  String get manifestProviders;

  /// No description provided for @manifestNoItems.
  ///
  /// In zh, this message translates to:
  /// **'无 {name}'**
  String manifestNoItems(String name);

  /// No description provided for @manifestExported.
  ///
  /// In zh, this message translates to:
  /// **'已导出'**
  String get manifestExported;

  /// No description provided for @apkNoAiSession.
  ///
  /// In zh, this message translates to:
  /// **'未关联 AI 分析会话'**
  String get apkNoAiSession;

  /// No description provided for @apkAiAnalyze.
  ///
  /// In zh, this message translates to:
  /// **'AI分析'**
  String get apkAiAnalyze;

  /// No description provided for @apkSentToAi.
  ///
  /// In zh, this message translates to:
  /// **'已发送到 AI：分析 {name}'**
  String apkSentToAi(String name);

  /// No description provided for @apkAnalyzeSmaliPrompt.
  ///
  /// In zh, this message translates to:
  /// **'请分析 {className} 的 Smali 代码，解释逻辑并给出可能的 Hook 点。'**
  String apkAnalyzeSmaliPrompt(String className);

  /// No description provided for @apkAnalyzeJavaPrompt.
  ///
  /// In zh, this message translates to:
  /// **'请分析 {className} 的反编译 Java 代码，解释逻辑并给出可能的 Hook 点。'**
  String apkAnalyzeJavaPrompt(String className);

  /// No description provided for @undo.
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In zh, this message translates to:
  /// **'重做'**
  String get redo;

  /// No description provided for @sendToAi.
  ///
  /// In zh, this message translates to:
  /// **'发送给AI'**
  String get sendToAi;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In zh, this message translates to:
  /// **'再按一次返回退出'**
  String get pressBackAgainToExit;

  /// No description provided for @apkAnalyzeSelectedCode.
  ///
  /// In zh, this message translates to:
  /// **'以下是 {className} 的 {language} 代码片段，请帮我分析：\n\n{code}'**
  String apkAnalyzeSelectedCode(String className, String language, String code);

  /// No description provided for @dexSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索类名...'**
  String get dexSearchHint;

  /// No description provided for @dexNoClassFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到包含 \"{keyword}\" 的类'**
  String dexNoClassFound(String keyword);

  /// No description provided for @dexCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制: {name}'**
  String dexCopied(String name);

  /// No description provided for @dexCopyShortName.
  ///
  /// In zh, this message translates to:
  /// **'复制类名'**
  String get dexCopyShortName;

  /// No description provided for @dexCopyFullName.
  ///
  /// In zh, this message translates to:
  /// **'复制全限定类名'**
  String get dexCopyFullName;

  /// No description provided for @soAskAi.
  ///
  /// In zh, this message translates to:
  /// **'询问AI'**
  String get soAskAi;

  /// No description provided for @soSentToAi.
  ///
  /// In zh, this message translates to:
  /// **'已发送给 AI：分析 {name}'**
  String soSentToAi(String name);

  /// No description provided for @lsposedNotAvailable.
  ///
  /// In zh, this message translates to:
  /// **'LSPosed 服务不可用，请确保模块已在 LSPosed 中激活并重启应用'**
  String get lsposedNotAvailable;

  /// No description provided for @lsposedAddingScope.
  ///
  /// In zh, this message translates to:
  /// **'正在请求添加 {name} 到作用域...'**
  String lsposedAddingScope(String name);

  /// No description provided for @lsposedScopeRequestedCheckNotification.
  ///
  /// In zh, this message translates to:
  /// **'已请求添加 {name} 到作用域，请查看通知栏并允许'**
  String lsposedScopeRequestedCheckNotification(String name);

  /// No description provided for @lsposedAddFailed.
  ///
  /// In zh, this message translates to:
  /// **'添加 {name} 失败'**
  String lsposedAddFailed(String name);

  /// No description provided for @lsposedAddFailedService.
  ///
  /// In zh, this message translates to:
  /// **'添加失败: LSPosed 服务不可用'**
  String get lsposedAddFailedService;

  /// No description provided for @aiMethodDetail.
  ///
  /// In zh, this message translates to:
  /// **'方法详情'**
  String get aiMethodDetail;

  /// No description provided for @aiMethodName.
  ///
  /// In zh, this message translates to:
  /// **'方法名'**
  String get aiMethodName;

  /// No description provided for @aiMethodModifier.
  ///
  /// In zh, this message translates to:
  /// **'修饰符'**
  String get aiMethodModifier;

  /// No description provided for @aiMethodReturnType.
  ///
  /// In zh, this message translates to:
  /// **'返回类型'**
  String get aiMethodReturnType;

  /// No description provided for @aiMethodParams.
  ///
  /// In zh, this message translates to:
  /// **'参数列表'**
  String get aiMethodParams;

  /// No description provided for @aiMethodClass.
  ///
  /// In zh, this message translates to:
  /// **'所属类'**
  String get aiMethodClass;

  /// No description provided for @aiMethodHookHint.
  ///
  /// In zh, this message translates to:
  /// **'Hook 指引'**
  String get aiMethodHookHint;

  /// No description provided for @aiMethodCopyFull.
  ///
  /// In zh, this message translates to:
  /// **'复制完整类名.方法名'**
  String get aiMethodCopyFull;

  /// No description provided for @overlayMemoryToolTitle.
  ///
  /// In zh, this message translates to:
  /// **'Memory Tool'**
  String get overlayMemoryToolTitle;

  /// No description provided for @overlayFloatingToolWindow.
  ///
  /// In zh, this message translates to:
  /// **'悬浮工具窗口'**
  String get overlayFloatingToolWindow;

  /// No description provided for @overlayWindowNotificationContent.
  ///
  /// In zh, this message translates to:
  /// **'悬浮窗运行中'**
  String get overlayWindowNotificationContent;

  /// No description provided for @overlayWindowFallbackTitle.
  ///
  /// In zh, this message translates to:
  /// **'Overlay Window'**
  String get overlayWindowFallbackTitle;

  /// No description provided for @overlayWindowUnknownSceneTitle.
  ///
  /// In zh, this message translates to:
  /// **'悬浮场景不可用'**
  String get overlayWindowUnknownSceneTitle;

  /// No description provided for @overlayWindowUnknownSceneDescription.
  ///
  /// In zh, this message translates to:
  /// **'当前收到的悬浮场景未注册，已阻止继续渲染。'**
  String get overlayWindowUnknownSceneDescription;

  /// No description provided for @overlayQuickWorkspace.
  ///
  /// In zh, this message translates to:
  /// **'快速工作区'**
  String get overlayQuickWorkspace;

  /// No description provided for @overlayQuickWorkspaceDescription.
  ///
  /// In zh, this message translates to:
  /// **'点击悬浮气泡可以展开面板，使用右上角按钮可最小化或关闭。'**
  String get overlayQuickWorkspaceDescription;

  /// No description provided for @overlayBubbleFeatureTitle.
  ///
  /// In zh, this message translates to:
  /// **'悬浮气泡'**
  String get overlayBubbleFeatureTitle;

  /// No description provided for @overlayBubbleFeatureDescription.
  ///
  /// In zh, this message translates to:
  /// **'单击即可展开面板。'**
  String get overlayBubbleFeatureDescription;

  /// No description provided for @overlayPanelFeatureTitle.
  ///
  /// In zh, this message translates to:
  /// **'稳定面板'**
  String get overlayPanelFeatureTitle;

  /// No description provided for @overlayPanelFeatureDescription.
  ///
  /// In zh, this message translates to:
  /// **'使用普通 Material 渲染，降低显示伪影风险。'**
  String get overlayPanelFeatureDescription;

  /// No description provided for @overlayConnected.
  ///
  /// In zh, this message translates to:
  /// **'悬浮窗已连接'**
  String get overlayConnected;

  /// No description provided for @memoryToolTabSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get memoryToolTabSearch;

  /// No description provided for @memoryToolTabBrowse.
  ///
  /// In zh, this message translates to:
  /// **'浏览'**
  String get memoryToolTabBrowse;

  /// No description provided for @memoryToolTabPointer.
  ///
  /// In zh, this message translates to:
  /// **'指针'**
  String get memoryToolTabPointer;

  /// No description provided for @memoryToolTabEdit.
  ///
  /// In zh, this message translates to:
  /// **'修改'**
  String get memoryToolTabEdit;

  /// No description provided for @memoryToolTabSaved.
  ///
  /// In zh, this message translates to:
  /// **'暂存'**
  String get memoryToolTabSaved;

  /// No description provided for @memoryToolTabWatch.
  ///
  /// In zh, this message translates to:
  /// **'监视'**
  String get memoryToolTabWatch;

  /// No description provided for @memoryToolSearchTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'搜索参数'**
  String get memoryToolSearchTabTitle;

  /// No description provided for @memoryToolSearchTabSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'用于放首次搜索、范围缩小和读取入口。'**
  String get memoryToolSearchTabSubtitle;

  /// No description provided for @memoryToolSearchModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'模式'**
  String get memoryToolSearchModeLabel;

  /// No description provided for @memoryToolActionPanelTitle.
  ///
  /// In zh, this message translates to:
  /// **'操作入口'**
  String get memoryToolActionPanelTitle;

  /// No description provided for @memoryToolActionPanelSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'保留给首次扫描、继续筛选和读取操作。'**
  String get memoryToolActionPanelSubtitle;

  /// No description provided for @memoryToolFieldValue.
  ///
  /// In zh, this message translates to:
  /// **'数值'**
  String get memoryToolFieldValue;

  /// No description provided for @memoryToolFieldValuePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'100.0'**
  String get memoryToolFieldValuePlaceholder;

  /// No description provided for @memoryToolFieldValueHint.
  ///
  /// In zh, this message translates to:
  /// **'输入要搜索的值'**
  String get memoryToolFieldValueHint;

  /// No description provided for @memoryToolFieldType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get memoryToolFieldType;

  /// No description provided for @memoryToolFieldTypePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'Int32'**
  String get memoryToolFieldTypePlaceholder;

  /// No description provided for @memoryToolFieldScope.
  ///
  /// In zh, this message translates to:
  /// **'范围'**
  String get memoryToolFieldScope;

  /// No description provided for @memoryToolFieldScopePlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'全部内存'**
  String get memoryToolFieldScopePlaceholder;

  /// No description provided for @memoryToolFieldSearchMode.
  ///
  /// In zh, this message translates to:
  /// **'搜索模式'**
  String get memoryToolFieldSearchMode;

  /// No description provided for @memoryToolFieldFuzzyMode.
  ///
  /// In zh, this message translates to:
  /// **'模糊条件'**
  String get memoryToolFieldFuzzyMode;

  /// No description provided for @memoryToolFieldValueCategory.
  ///
  /// In zh, this message translates to:
  /// **'搜索类型'**
  String get memoryToolFieldValueCategory;

  /// No description provided for @memoryToolFieldValueTypeOption.
  ///
  /// In zh, this message translates to:
  /// **'搜索格式'**
  String get memoryToolFieldValueTypeOption;

  /// No description provided for @memoryToolFieldRangeSection.
  ///
  /// In zh, this message translates to:
  /// **'自定义区段'**
  String get memoryToolFieldRangeSection;

  /// No description provided for @memoryToolTextEncodingLabel.
  ///
  /// In zh, this message translates to:
  /// **'文本编码'**
  String get memoryToolTextEncodingLabel;

  /// No description provided for @memoryToolTextEncodingUtf8.
  ///
  /// In zh, this message translates to:
  /// **'UTF-8'**
  String get memoryToolTextEncodingUtf8;

  /// No description provided for @memoryToolTextEncodingUtf16Le.
  ///
  /// In zh, this message translates to:
  /// **'UTF-16LE'**
  String get memoryToolTextEncodingUtf16Le;

  /// No description provided for @memoryToolSearchExact.
  ///
  /// In zh, this message translates to:
  /// **'精确搜索'**
  String get memoryToolSearchExact;

  /// No description provided for @memoryToolSearchFuzzy.
  ///
  /// In zh, this message translates to:
  /// **'模糊搜索'**
  String get memoryToolSearchFuzzy;

  /// No description provided for @memoryToolSearchFuzzyUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知初值'**
  String get memoryToolSearchFuzzyUnknown;

  /// No description provided for @memoryToolSearchFuzzyUnchanged.
  ///
  /// In zh, this message translates to:
  /// **'无变化'**
  String get memoryToolSearchFuzzyUnchanged;

  /// No description provided for @memoryToolSearchFuzzyChanged.
  ///
  /// In zh, this message translates to:
  /// **'有变化'**
  String get memoryToolSearchFuzzyChanged;

  /// No description provided for @memoryToolSearchFuzzyIncreased.
  ///
  /// In zh, this message translates to:
  /// **'增加了'**
  String get memoryToolSearchFuzzyIncreased;

  /// No description provided for @memoryToolSearchFuzzyDecreased.
  ///
  /// In zh, this message translates to:
  /// **'减少了'**
  String get memoryToolSearchFuzzyDecreased;

  /// No description provided for @memoryToolSearchFuzzyHint.
  ///
  /// In zh, this message translates to:
  /// **'模糊首次扫描可不填数值，继续筛选时再输入当前值。'**
  String get memoryToolSearchFuzzyHint;

  /// No description provided for @memoryToolSearchFuzzyUnsupportedHint.
  ///
  /// In zh, this message translates to:
  /// **'模糊搜索目前只支持固定长度数值类型。'**
  String get memoryToolSearchFuzzyUnsupportedHint;

  /// No description provided for @memoryToolSearchBytesHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 12 34 AB CD'**
  String get memoryToolSearchBytesHint;

  /// No description provided for @memoryToolSearchTextHint.
  ///
  /// In zh, this message translates to:
  /// **'输入要搜索的文本'**
  String get memoryToolSearchTextHint;

  /// No description provided for @memoryToolSearchTypePendingHint.
  ///
  /// In zh, this message translates to:
  /// **'当前搜索类型尚未接入扫描内核。'**
  String get memoryToolSearchTypePendingHint;

  /// No description provided for @memoryToolRangePresetPendingHint.
  ///
  /// In zh, this message translates to:
  /// **'当前版本仍按全部可读内存扫描，范围预设暂未下发生效。'**
  String get memoryToolRangePresetPendingHint;

  /// No description provided for @memoryToolEndianLabel.
  ///
  /// In zh, this message translates to:
  /// **'小端序'**
  String get memoryToolEndianLabel;

  /// No description provided for @memoryToolValueCategoryInteger.
  ///
  /// In zh, this message translates to:
  /// **'整数'**
  String get memoryToolValueCategoryInteger;

  /// No description provided for @memoryToolValueCategoryDecimal.
  ///
  /// In zh, this message translates to:
  /// **'小数'**
  String get memoryToolValueCategoryDecimal;

  /// No description provided for @memoryToolValueCategoryBytes.
  ///
  /// In zh, this message translates to:
  /// **'字节'**
  String get memoryToolValueCategoryBytes;

  /// No description provided for @memoryToolValueCategoryText.
  ///
  /// In zh, this message translates to:
  /// **'文本'**
  String get memoryToolValueCategoryText;

  /// No description provided for @memoryToolValueCategoryGroup.
  ///
  /// In zh, this message translates to:
  /// **'联合'**
  String get memoryToolValueCategoryGroup;

  /// No description provided for @memoryToolValueCategoryAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'高级'**
  String get memoryToolValueCategoryAdvanced;

  /// No description provided for @memoryToolValueTypeI8.
  ///
  /// In zh, this message translates to:
  /// **'I8'**
  String get memoryToolValueTypeI8;

  /// No description provided for @memoryToolValueTypeI16.
  ///
  /// In zh, this message translates to:
  /// **'I16'**
  String get memoryToolValueTypeI16;

  /// No description provided for @memoryToolValueTypeI32.
  ///
  /// In zh, this message translates to:
  /// **'I32'**
  String get memoryToolValueTypeI32;

  /// No description provided for @memoryToolValueTypeI64.
  ///
  /// In zh, this message translates to:
  /// **'I64'**
  String get memoryToolValueTypeI64;

  /// No description provided for @memoryToolValueTypeF32.
  ///
  /// In zh, this message translates to:
  /// **'F32'**
  String get memoryToolValueTypeF32;

  /// No description provided for @memoryToolValueTypeF64.
  ///
  /// In zh, this message translates to:
  /// **'F64'**
  String get memoryToolValueTypeF64;

  /// No description provided for @memoryToolValueTypeBytes.
  ///
  /// In zh, this message translates to:
  /// **'AOB'**
  String get memoryToolValueTypeBytes;

  /// No description provided for @memoryToolValueTypeXor.
  ///
  /// In zh, this message translates to:
  /// **'XOR'**
  String get memoryToolValueTypeXor;

  /// No description provided for @memoryToolValueTypeAuto.
  ///
  /// In zh, this message translates to:
  /// **'AUTO'**
  String get memoryToolValueTypeAuto;

  /// No description provided for @memoryToolValueTypeText.
  ///
  /// In zh, this message translates to:
  /// **'TEXT'**
  String get memoryToolValueTypeText;

  /// No description provided for @memoryToolValueTypeGroup.
  ///
  /// In zh, this message translates to:
  /// **'联合'**
  String get memoryToolValueTypeGroup;

  /// No description provided for @memoryToolRangePresetCommon.
  ///
  /// In zh, this message translates to:
  /// **'常用'**
  String get memoryToolRangePresetCommon;

  /// No description provided for @memoryToolRangePresetJava.
  ///
  /// In zh, this message translates to:
  /// **'Java'**
  String get memoryToolRangePresetJava;

  /// No description provided for @memoryToolRangePresetNative.
  ///
  /// In zh, this message translates to:
  /// **'Native'**
  String get memoryToolRangePresetNative;

  /// No description provided for @memoryToolRangePresetCode.
  ///
  /// In zh, this message translates to:
  /// **'代码'**
  String get memoryToolRangePresetCode;

  /// No description provided for @memoryToolRangePresetAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get memoryToolRangePresetAll;

  /// No description provided for @memoryToolRangePresetCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get memoryToolRangePresetCustom;

  /// No description provided for @memoryToolRangeSectionAnonymous.
  ///
  /// In zh, this message translates to:
  /// **'匿名'**
  String get memoryToolRangeSectionAnonymous;

  /// No description provided for @memoryToolRangeSectionJava.
  ///
  /// In zh, this message translates to:
  /// **'Java'**
  String get memoryToolRangeSectionJava;

  /// No description provided for @memoryToolRangeSectionJavaHeap.
  ///
  /// In zh, this message translates to:
  /// **'Java Heap'**
  String get memoryToolRangeSectionJavaHeap;

  /// No description provided for @memoryToolRangeSectionCAlloc.
  ///
  /// In zh, this message translates to:
  /// **'C Alloc'**
  String get memoryToolRangeSectionCAlloc;

  /// No description provided for @memoryToolRangeSectionCHeap.
  ///
  /// In zh, this message translates to:
  /// **'C Heap'**
  String get memoryToolRangeSectionCHeap;

  /// No description provided for @memoryToolRangeSectionCData.
  ///
  /// In zh, this message translates to:
  /// **'C Data'**
  String get memoryToolRangeSectionCData;

  /// No description provided for @memoryToolRangeSectionCBss.
  ///
  /// In zh, this message translates to:
  /// **'C Bss'**
  String get memoryToolRangeSectionCBss;

  /// No description provided for @memoryToolRangeSectionCodeApp.
  ///
  /// In zh, this message translates to:
  /// **'应用代码'**
  String get memoryToolRangeSectionCodeApp;

  /// No description provided for @memoryToolRangeSectionCodeSys.
  ///
  /// In zh, this message translates to:
  /// **'系统代码'**
  String get memoryToolRangeSectionCodeSys;

  /// No description provided for @memoryToolRangeSectionStack.
  ///
  /// In zh, this message translates to:
  /// **'栈'**
  String get memoryToolRangeSectionStack;

  /// No description provided for @memoryToolRangeSectionAshmem.
  ///
  /// In zh, this message translates to:
  /// **'Ashmem'**
  String get memoryToolRangeSectionAshmem;

  /// No description provided for @memoryToolRangeSectionOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get memoryToolRangeSectionOther;

  /// No description provided for @memoryToolRangeSectionBad.
  ///
  /// In zh, this message translates to:
  /// **'Bad'**
  String get memoryToolRangeSectionBad;

  /// No description provided for @memoryToolActionFirstScan.
  ///
  /// In zh, this message translates to:
  /// **'首次扫描'**
  String get memoryToolActionFirstScan;

  /// No description provided for @memoryToolActionNextScan.
  ///
  /// In zh, this message translates to:
  /// **'继续筛选'**
  String get memoryToolActionNextScan;

  /// No description provided for @memoryToolActionRead.
  ///
  /// In zh, this message translates to:
  /// **'读取'**
  String get memoryToolActionRead;

  /// No description provided for @memoryToolActionReset.
  ///
  /// In zh, this message translates to:
  /// **'重置会话'**
  String get memoryToolActionReset;

  /// No description provided for @memoryToolEditTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'修改工作区'**
  String get memoryToolEditTabTitle;

  /// No description provided for @memoryToolEditTabSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'这里适合放指定地址写入、批量修改和冻结入口。'**
  String get memoryToolEditTabSubtitle;

  /// No description provided for @memoryToolEditActionWriteValue.
  ///
  /// In zh, this message translates to:
  /// **'向目标地址写入新数值'**
  String get memoryToolEditActionWriteValue;

  /// No description provided for @memoryToolEditActionFreezeValue.
  ///
  /// In zh, this message translates to:
  /// **'把结果加入冻结列表并保持值不变'**
  String get memoryToolEditActionFreezeValue;

  /// No description provided for @memoryToolEditActionBatchWrite.
  ///
  /// In zh, this message translates to:
  /// **'对筛选结果执行批量写入'**
  String get memoryToolEditActionBatchWrite;

  /// No description provided for @memoryToolPatchTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'补丁与脚本'**
  String get memoryToolPatchTabTitle;

  /// No description provided for @memoryToolPatchTabSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'适合放 Hex 补丁、汇编修改和恢复原值。'**
  String get memoryToolPatchTabSubtitle;

  /// No description provided for @memoryToolPatchActionHex.
  ///
  /// In zh, this message translates to:
  /// **'Hex Patch 编辑入口'**
  String get memoryToolPatchActionHex;

  /// No description provided for @memoryToolPatchActionAsm.
  ///
  /// In zh, this message translates to:
  /// **'汇编修改入口'**
  String get memoryToolPatchActionAsm;

  /// No description provided for @memoryToolPatchActionRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复原始值与补丁'**
  String get memoryToolPatchActionRestore;

  /// No description provided for @memoryToolWatchTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'监视列表'**
  String get memoryToolWatchTabTitle;

  /// No description provided for @memoryToolWatchTabSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'这里适合展示常驻监视值和冻结状态。'**
  String get memoryToolWatchTabSubtitle;

  /// No description provided for @memoryToolSessionTitle.
  ///
  /// In zh, this message translates to:
  /// **'搜索会话'**
  String get memoryToolSessionTitle;

  /// No description provided for @memoryToolSessionEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前还没有活动会话，先执行一次首次扫描。'**
  String get memoryToolSessionEmpty;

  /// No description provided for @memoryToolSessionMismatch.
  ///
  /// In zh, this message translates to:
  /// **'当前会话不属于这个进程，请重新执行首次扫描。'**
  String get memoryToolSessionMismatch;

  /// No description provided for @memoryToolSessionPid.
  ///
  /// In zh, this message translates to:
  /// **'会话 PID'**
  String get memoryToolSessionPid;

  /// No description provided for @memoryToolSessionRegionCount.
  ///
  /// In zh, this message translates to:
  /// **'区段数'**
  String get memoryToolSessionRegionCount;

  /// No description provided for @memoryToolSessionResultCount.
  ///
  /// In zh, this message translates to:
  /// **'结果数'**
  String get memoryToolSessionResultCount;

  /// No description provided for @memoryToolSessionSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'选中数'**
  String get memoryToolSessionSelectedCount;

  /// No description provided for @memoryToolSessionPageCount.
  ///
  /// In zh, this message translates to:
  /// **'分页数'**
  String get memoryToolSessionPageCount;

  /// No description provided for @memoryToolSessionRenderedCount.
  ///
  /// In zh, this message translates to:
  /// **'当前渲染'**
  String get memoryToolSessionRenderedCount;

  /// No description provided for @memoryToolSessionBoundToCurrent.
  ///
  /// In zh, this message translates to:
  /// **'已绑定当前进程'**
  String get memoryToolSessionBoundToCurrent;

  /// No description provided for @memoryToolTaskFirstScanTitle.
  ///
  /// In zh, this message translates to:
  /// **'首次扫描进行中'**
  String get memoryToolTaskFirstScanTitle;

  /// No description provided for @memoryToolTaskNextScanTitle.
  ///
  /// In zh, this message translates to:
  /// **'继续筛选进行中'**
  String get memoryToolTaskNextScanTitle;

  /// No description provided for @memoryToolTaskRunningHint.
  ///
  /// In zh, this message translates to:
  /// **'正在读取目标进程内存，期间可以取消扫描。'**
  String get memoryToolTaskRunningHint;

  /// No description provided for @memoryToolTaskElapsedLabel.
  ///
  /// In zh, this message translates to:
  /// **'耗时'**
  String get memoryToolTaskElapsedLabel;

  /// No description provided for @memoryToolTaskRegionsLabel.
  ///
  /// In zh, this message translates to:
  /// **'区段'**
  String get memoryToolTaskRegionsLabel;

  /// No description provided for @memoryToolTaskEntriesLabel.
  ///
  /// In zh, this message translates to:
  /// **'候选'**
  String get memoryToolTaskEntriesLabel;

  /// No description provided for @memoryToolTaskBytesLabel.
  ///
  /// In zh, this message translates to:
  /// **'字节'**
  String get memoryToolTaskBytesLabel;

  /// No description provided for @memoryToolTaskResultCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'命中'**
  String get memoryToolTaskResultCountLabel;

  /// No description provided for @memoryToolTaskCancelAction.
  ///
  /// In zh, this message translates to:
  /// **'取消扫描'**
  String get memoryToolTaskCancelAction;

  /// No description provided for @memoryToolTaskCancelled.
  ///
  /// In zh, this message translates to:
  /// **'扫描已取消。'**
  String get memoryToolTaskCancelled;

  /// No description provided for @memoryToolTaskFailedFallback.
  ///
  /// In zh, this message translates to:
  /// **'扫描失败，请重试。'**
  String get memoryToolTaskFailedFallback;

  /// No description provided for @memoryToolResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'命中结果'**
  String get memoryToolResultTitle;

  /// No description provided for @memoryToolResultEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前没有命中结果。'**
  String get memoryToolResultEmpty;

  /// No description provided for @memoryToolResultInactiveHint.
  ///
  /// In zh, this message translates to:
  /// **'执行首次扫描后，这里会显示命中地址。'**
  String get memoryToolResultInactiveHint;

  /// No description provided for @memoryToolResultAddress.
  ///
  /// In zh, this message translates to:
  /// **'地址'**
  String get memoryToolResultAddress;

  /// No description provided for @memoryToolResultRegion.
  ///
  /// In zh, this message translates to:
  /// **'区段'**
  String get memoryToolResultRegion;

  /// No description provided for @memoryToolResultType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get memoryToolResultType;

  /// No description provided for @memoryToolResultValue.
  ///
  /// In zh, this message translates to:
  /// **'值'**
  String get memoryToolResultValue;

  /// No description provided for @memoryToolResultPreviousValue.
  ///
  /// In zh, this message translates to:
  /// **'上次值'**
  String get memoryToolResultPreviousValue;

  /// No description provided for @memoryToolFrozenBadge.
  ///
  /// In zh, this message translates to:
  /// **'冻结'**
  String get memoryToolFrozenBadge;

  /// No description provided for @memoryToolResultDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'结果详情'**
  String get memoryToolResultDetailTitle;

  /// No description provided for @memoryToolResultDetailActionsLabel.
  ///
  /// In zh, this message translates to:
  /// **'快捷操作'**
  String get memoryToolResultDetailActionsLabel;

  /// No description provided for @memoryToolResultDetailActionEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get memoryToolResultDetailActionEdit;

  /// No description provided for @memoryToolResultDetailActionWatch.
  ///
  /// In zh, this message translates to:
  /// **'加入监视'**
  String get memoryToolResultDetailActionWatch;

  /// No description provided for @memoryToolResultDetailActionCopyAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制地址'**
  String get memoryToolResultDetailActionCopyAddress;

  /// No description provided for @memoryToolResultDetailActionCopyValue.
  ///
  /// In zh, this message translates to:
  /// **'复制数值'**
  String get memoryToolResultDetailActionCopyValue;

  /// No description provided for @memoryToolResultActionPointerScan.
  ///
  /// In zh, this message translates to:
  /// **'指针搜索'**
  String get memoryToolResultActionPointerScan;

  /// No description provided for @memoryToolResultActionAutoChaseStatic.
  ///
  /// In zh, this message translates to:
  /// **'一键寻址'**
  String get memoryToolResultActionAutoChaseStatic;

  /// No description provided for @memoryToolResultActionJumpToPointer.
  ///
  /// In zh, this message translates to:
  /// **'跳转到指针'**
  String get memoryToolResultActionJumpToPointer;

  /// No description provided for @memoryToolResultActionPreviewMemoryBlock.
  ///
  /// In zh, this message translates to:
  /// **'预览内存块'**
  String get memoryToolResultActionPreviewMemoryBlock;

  /// No description provided for @memoryToolResultActionOffsetPreview.
  ///
  /// In zh, this message translates to:
  /// **'偏移量计算'**
  String get memoryToolResultActionOffsetPreview;

  /// No description provided for @memoryToolJumpAddressTitle.
  ///
  /// In zh, this message translates to:
  /// **'地址跳转'**
  String get memoryToolJumpAddressTitle;

  /// No description provided for @memoryToolJumpAddressFieldLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标地址'**
  String get memoryToolJumpAddressFieldLabel;

  /// No description provided for @memoryToolJumpAddressAction.
  ///
  /// In zh, this message translates to:
  /// **'跳转到目标地址'**
  String get memoryToolJumpAddressAction;

  /// No description provided for @memoryToolJumpAddressInvalid.
  ///
  /// In zh, this message translates to:
  /// **'地址格式无效'**
  String get memoryToolJumpAddressInvalid;

  /// No description provided for @memoryToolResultActionCopyHex.
  ///
  /// In zh, this message translates to:
  /// **'复制十六进制'**
  String get memoryToolResultActionCopyHex;

  /// No description provided for @memoryToolResultActionCopyReverseHex.
  ///
  /// In zh, this message translates to:
  /// **'复制反十六进制'**
  String get memoryToolResultActionCopyReverseHex;

  /// No description provided for @memoryToolPointerScanTitle.
  ///
  /// In zh, this message translates to:
  /// **'指针搜索'**
  String get memoryToolPointerScanTitle;

  /// No description provided for @memoryToolPointerAutoChaseTitle.
  ///
  /// In zh, this message translates to:
  /// **'一键寻址'**
  String get memoryToolPointerAutoChaseTitle;

  /// No description provided for @memoryToolPointerTargetAddressLabel.
  ///
  /// In zh, this message translates to:
  /// **'目标地址'**
  String get memoryToolPointerTargetAddressLabel;

  /// No description provided for @memoryToolPointerWidthLabel.
  ///
  /// In zh, this message translates to:
  /// **'指针宽度'**
  String get memoryToolPointerWidthLabel;

  /// No description provided for @memoryToolPointerMaxOffsetLabel.
  ///
  /// In zh, this message translates to:
  /// **'最大偏移'**
  String get memoryToolPointerMaxOffsetLabel;

  /// No description provided for @memoryToolPointerMaxDepthLabel.
  ///
  /// In zh, this message translates to:
  /// **'指针层数'**
  String get memoryToolPointerMaxDepthLabel;

  /// No description provided for @memoryToolPointerAlignmentLabel.
  ///
  /// In zh, this message translates to:
  /// **'对齐步长'**
  String get memoryToolPointerAlignmentLabel;

  /// No description provided for @memoryToolPointerAlignmentPointerWidth.
  ///
  /// In zh, this message translates to:
  /// **'按指针宽度'**
  String get memoryToolPointerAlignmentPointerWidth;

  /// No description provided for @memoryToolPointerInvalidMaxOffset.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效偏移量'**
  String get memoryToolPointerInvalidMaxOffset;

  /// No description provided for @memoryToolPointerInvalidMaxDepth.
  ///
  /// In zh, this message translates to:
  /// **'请输入 1 到 12 的层数'**
  String get memoryToolPointerInvalidMaxDepth;

  /// No description provided for @memoryToolPointerActionContinueSearch.
  ///
  /// In zh, this message translates to:
  /// **'继续搜索上一层指针'**
  String get memoryToolPointerActionContinueSearch;

  /// No description provided for @memoryToolPointerActionJumpToTarget.
  ///
  /// In zh, this message translates to:
  /// **'跳转到指针目标'**
  String get memoryToolPointerActionJumpToTarget;

  /// No description provided for @memoryToolPointerActionCopyPointerAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制指针地址'**
  String get memoryToolPointerActionCopyPointerAddress;

  /// No description provided for @memoryToolPointerActionCopyPointedAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制指向地址'**
  String get memoryToolPointerActionCopyPointedAddress;

  /// No description provided for @memoryToolPointerActionCopyTargetAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制目标地址'**
  String get memoryToolPointerActionCopyTargetAddress;

  /// No description provided for @memoryToolPointerActionCopyExpression.
  ///
  /// In zh, this message translates to:
  /// **'复制表达式'**
  String get memoryToolPointerActionCopyExpression;

  /// No description provided for @memoryToolPointerOffsetLabel.
  ///
  /// In zh, this message translates to:
  /// **'偏移'**
  String get memoryToolPointerOffsetLabel;

  /// No description provided for @memoryToolPointerBaseAddressLabel.
  ///
  /// In zh, this message translates to:
  /// **'基址'**
  String get memoryToolPointerBaseAddressLabel;

  /// No description provided for @memoryToolPointerPointerAddressLabel.
  ///
  /// In zh, this message translates to:
  /// **'指针地址'**
  String get memoryToolPointerPointerAddressLabel;

  /// No description provided for @memoryToolPointerBadgeAuto.
  ///
  /// In zh, this message translates to:
  /// **'推荐'**
  String get memoryToolPointerBadgeAuto;

  /// No description provided for @memoryToolPointerBadgeStatic.
  ///
  /// In zh, this message translates to:
  /// **'静态区'**
  String get memoryToolPointerBadgeStatic;

  /// No description provided for @memoryToolPointerEmpty.
  ///
  /// In zh, this message translates to:
  /// **'从搜索、浏览或暂存结果长按并选择指针搜索'**
  String get memoryToolPointerEmpty;

  /// No description provided for @memoryToolPointerLoadedCount.
  ///
  /// In zh, this message translates to:
  /// **'已加载 {loaded} / 总计 {total}'**
  String memoryToolPointerLoadedCount(int loaded, int total);

  /// No description provided for @memoryToolPointerTaskRunningTitle.
  ///
  /// In zh, this message translates to:
  /// **'指针搜索进行中'**
  String get memoryToolPointerTaskRunningTitle;

  /// No description provided for @memoryToolPointerStopReasonStaticReached.
  ///
  /// In zh, this message translates to:
  /// **'已命中静态区'**
  String get memoryToolPointerStopReasonStaticReached;

  /// No description provided for @memoryToolPointerStopReasonNoMorePointers.
  ///
  /// In zh, this message translates to:
  /// **'无更多上层指针'**
  String get memoryToolPointerStopReasonNoMorePointers;

  /// No description provided for @memoryToolPointerStopReasonMaxDepth.
  ///
  /// In zh, this message translates to:
  /// **'已达指针层数'**
  String get memoryToolPointerStopReasonMaxDepth;

  /// No description provided for @memoryToolPointerStopReasonCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get memoryToolPointerStopReasonCancelled;

  /// No description provided for @memoryToolPointerStopReasonFailed.
  ///
  /// In zh, this message translates to:
  /// **'扫描失败'**
  String get memoryToolPointerStopReasonFailed;

  /// No description provided for @memoryToolOffsetPreviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'偏移量计算'**
  String get memoryToolOffsetPreviewTitle;

  /// No description provided for @memoryToolOffsetPreviewOffsetLabel.
  ///
  /// In zh, this message translates to:
  /// **'偏移量'**
  String get memoryToolOffsetPreviewOffsetLabel;

  /// No description provided for @memoryToolOffsetPreviewHexLabel.
  ///
  /// In zh, this message translates to:
  /// **'HEX'**
  String get memoryToolOffsetPreviewHexLabel;

  /// No description provided for @memoryToolOffsetPreviewTargetAddress.
  ///
  /// In zh, this message translates to:
  /// **'目标地址'**
  String get memoryToolOffsetPreviewTargetAddress;

  /// No description provided for @memoryToolOffsetPreviewTargetValue.
  ///
  /// In zh, this message translates to:
  /// **'目标数值'**
  String get memoryToolOffsetPreviewTargetValue;

  /// No description provided for @memoryToolOffsetPreviewInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效偏移量'**
  String get memoryToolOffsetPreviewInvalid;

  /// No description provided for @memoryToolOffsetPreviewUnreadable.
  ///
  /// In zh, this message translates to:
  /// **'当前地址不可读'**
  String get memoryToolOffsetPreviewUnreadable;

  /// No description provided for @memoryToolBrowseEmpty.
  ///
  /// In zh, this message translates to:
  /// **'从搜索结果长按并选择预览内存块'**
  String get memoryToolBrowseEmpty;

  /// No description provided for @memoryToolResultActionTitle.
  ///
  /// In zh, this message translates to:
  /// **'更多操作'**
  String get memoryToolResultActionTitle;

  /// No description provided for @memoryToolResultActionSelectCurrent.
  ///
  /// In zh, this message translates to:
  /// **'选中当前项'**
  String get memoryToolResultActionSelectCurrent;

  /// No description provided for @memoryToolResultActionSelectCurrentHint.
  ///
  /// In zh, this message translates to:
  /// **'把当前结果加入选择集，便于后续统一处理。'**
  String get memoryToolResultActionSelectCurrentHint;

  /// No description provided for @memoryToolResultActionStartMultiSelect.
  ///
  /// In zh, this message translates to:
  /// **'进入多选模式'**
  String get memoryToolResultActionStartMultiSelect;

  /// No description provided for @memoryToolResultActionStartMultiSelectHint.
  ///
  /// In zh, this message translates to:
  /// **'从当前结果开始进行多选和批量操作。'**
  String get memoryToolResultActionStartMultiSelectHint;

  /// No description provided for @memoryToolResultActionBatchEdit.
  ///
  /// In zh, this message translates to:
  /// **'批量修改'**
  String get memoryToolResultActionBatchEdit;

  /// No description provided for @memoryToolResultActionBatchEditHint.
  ///
  /// In zh, this message translates to:
  /// **'为后续批量写入和筛选后的编辑预留入口。'**
  String get memoryToolResultActionBatchEditHint;

  /// No description provided for @memoryToolBatchEditIncrementUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'递增模式仅支持数值类型'**
  String get memoryToolBatchEditIncrementUnsupported;

  /// No description provided for @memoryToolBatchEditNoReadableResults.
  ///
  /// In zh, this message translates to:
  /// **'没有可读取的选中结果。'**
  String get memoryToolBatchEditNoReadableResults;

  /// No description provided for @memoryToolBatchEditIncrementLabel.
  ///
  /// In zh, this message translates to:
  /// **'递增'**
  String get memoryToolBatchEditIncrementLabel;

  /// No description provided for @memoryToolBatchEditStepLabel.
  ///
  /// In zh, this message translates to:
  /// **'步长'**
  String get memoryToolBatchEditStepLabel;

  /// No description provided for @memoryToolBatchEditPreviewLabel.
  ///
  /// In zh, this message translates to:
  /// **'预览'**
  String get memoryToolBatchEditPreviewLabel;

  /// No description provided for @memoryToolResultActionSaveToSaved.
  ///
  /// In zh, this message translates to:
  /// **'保存到暂存区'**
  String get memoryToolResultActionSaveToSaved;

  /// No description provided for @memoryToolResultActionSaveToSavedHint.
  ///
  /// In zh, this message translates to:
  /// **'把当前结果加入暂存区，便于后续集中编辑与冻结。'**
  String get memoryToolResultActionSaveToSavedHint;

  /// No description provided for @memoryToolSavedToSavedMessage.
  ///
  /// In zh, this message translates to:
  /// **'已保存 {count} 项到暂存区'**
  String memoryToolSavedToSavedMessage(Object count);

  /// No description provided for @memoryToolDebugAccessRead.
  ///
  /// In zh, this message translates to:
  /// **'读'**
  String get memoryToolDebugAccessRead;

  /// No description provided for @memoryToolDebugAccessWrite.
  ///
  /// In zh, this message translates to:
  /// **'写'**
  String get memoryToolDebugAccessWrite;

  /// No description provided for @memoryToolDebugAccessReadWrite.
  ///
  /// In zh, this message translates to:
  /// **'读写'**
  String get memoryToolDebugAccessReadWrite;

  /// No description provided for @memoryToolDebugBreakpointsTitle.
  ///
  /// In zh, this message translates to:
  /// **'断点列表'**
  String get memoryToolDebugBreakpointsTitle;

  /// No description provided for @memoryToolDebugBreakpointsTab.
  ///
  /// In zh, this message translates to:
  /// **'断点'**
  String get memoryToolDebugBreakpointsTab;

  /// No description provided for @memoryToolDebugWritersTitle.
  ///
  /// In zh, this message translates to:
  /// **'写入源'**
  String get memoryToolDebugWritersTitle;

  /// No description provided for @memoryToolDebugDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'详情'**
  String get memoryToolDebugDetailTitle;

  /// No description provided for @memoryToolDebugEmptyBreakpoints.
  ///
  /// In zh, this message translates to:
  /// **'还没有断点'**
  String get memoryToolDebugEmptyBreakpoints;

  /// No description provided for @memoryToolDebugEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get memoryToolDebugEnabled;

  /// No description provided for @memoryToolDebugDisabled.
  ///
  /// In zh, this message translates to:
  /// **'已禁用'**
  String get memoryToolDebugDisabled;

  /// No description provided for @memoryToolDebugPauseOnHit.
  ///
  /// In zh, this message translates to:
  /// **'命中即暂停'**
  String get memoryToolDebugPauseOnHit;

  /// No description provided for @memoryToolDebugRecordOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅记录'**
  String get memoryToolDebugRecordOnly;

  /// No description provided for @memoryToolDebugHitCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'次命中'**
  String get memoryToolDebugHitCountUnit;

  /// No description provided for @memoryToolDebugLastHitPrefix.
  ///
  /// In zh, this message translates to:
  /// **'最近命中'**
  String get memoryToolDebugLastHitPrefix;

  /// No description provided for @memoryToolDebugEmptyWriters.
  ///
  /// In zh, this message translates to:
  /// **'这个断点还没有命中'**
  String get memoryToolDebugEmptyWriters;

  /// No description provided for @memoryToolDebugThreadCountUnit.
  ///
  /// In zh, this message translates to:
  /// **'线程'**
  String get memoryToolDebugThreadCountUnit;

  /// No description provided for @memoryToolDebugEmptyDetail.
  ///
  /// In zh, this message translates to:
  /// **'选择一个写入源查看详情'**
  String get memoryToolDebugEmptyDetail;

  /// No description provided for @memoryToolDebugCurrentValue.
  ///
  /// In zh, this message translates to:
  /// **'当前值'**
  String get memoryToolDebugCurrentValue;

  /// No description provided for @memoryToolDebugNoHitYet.
  ///
  /// In zh, this message translates to:
  /// **'暂无命中'**
  String get memoryToolDebugNoHitYet;

  /// No description provided for @memoryToolDebugBreakpointAddress.
  ///
  /// In zh, this message translates to:
  /// **'断点地址'**
  String get memoryToolDebugBreakpointAddress;

  /// No description provided for @memoryToolDebugPointer.
  ///
  /// In zh, this message translates to:
  /// **'指针'**
  String get memoryToolDebugPointer;

  /// No description provided for @memoryToolDebugAnonymousModule.
  ///
  /// In zh, this message translates to:
  /// **'[匿名模块]'**
  String get memoryToolDebugAnonymousModule;

  /// No description provided for @memoryToolDebugModuleOffset.
  ///
  /// In zh, this message translates to:
  /// **'模块偏移'**
  String get memoryToolDebugModuleOffset;

  /// No description provided for @memoryToolDebugInstruction.
  ///
  /// In zh, this message translates to:
  /// **'指令'**
  String get memoryToolDebugInstruction;

  /// No description provided for @memoryToolDebugCommonRewrite.
  ///
  /// In zh, this message translates to:
  /// **'常见改写'**
  String get memoryToolDebugCommonRewrite;

  /// No description provided for @memoryToolDebugRecentHits.
  ///
  /// In zh, this message translates to:
  /// **'最近命中'**
  String get memoryToolDebugRecentHits;

  /// No description provided for @memoryToolDebugStatBreakpoints.
  ///
  /// In zh, this message translates to:
  /// **'断点'**
  String get memoryToolDebugStatBreakpoints;

  /// No description provided for @memoryToolDebugStatActive.
  ///
  /// In zh, this message translates to:
  /// **'活动'**
  String get memoryToolDebugStatActive;

  /// No description provided for @memoryToolDebugStatWriters.
  ///
  /// In zh, this message translates to:
  /// **'写入源'**
  String get memoryToolDebugStatWriters;

  /// No description provided for @memoryToolDebugStatCurrentHits.
  ///
  /// In zh, this message translates to:
  /// **'当前命中'**
  String get memoryToolDebugStatCurrentHits;

  /// No description provided for @memoryToolDebugStatPending.
  ///
  /// In zh, this message translates to:
  /// **'待处理'**
  String get memoryToolDebugStatPending;

  /// No description provided for @memoryToolDebugStatLength.
  ///
  /// In zh, this message translates to:
  /// **'长度'**
  String get memoryToolDebugStatLength;

  /// No description provided for @memoryToolDebugSelectProcessFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先选择进程'**
  String get memoryToolDebugSelectProcessFirst;

  /// No description provided for @memoryToolDebugSelectProcessHint.
  ///
  /// In zh, this message translates to:
  /// **'长按搜索结果、预览结果或暂存结果创建断点后，这里会显示命中记录和写入指令。'**
  String get memoryToolDebugSelectProcessHint;

  /// No description provided for @memoryToolDebugActionCopyValue.
  ///
  /// In zh, this message translates to:
  /// **'复制值'**
  String get memoryToolDebugActionCopyValue;

  /// No description provided for @memoryToolDebugActionCopyHex.
  ///
  /// In zh, this message translates to:
  /// **'复制 Hex'**
  String get memoryToolDebugActionCopyHex;

  /// No description provided for @memoryToolDebugActionCopyReverseHex.
  ///
  /// In zh, this message translates to:
  /// **'复制反序 Hex'**
  String get memoryToolDebugActionCopyReverseHex;

  /// No description provided for @memoryToolDebugActionBrowseAddress.
  ///
  /// In zh, this message translates to:
  /// **'浏览地址'**
  String get memoryToolDebugActionBrowseAddress;

  /// No description provided for @memoryToolDebugActionPointerScan.
  ///
  /// In zh, this message translates to:
  /// **'指针扫描'**
  String get memoryToolDebugActionPointerScan;

  /// No description provided for @memoryToolDebugActionAutoChase.
  ///
  /// In zh, this message translates to:
  /// **'自动追踪'**
  String get memoryToolDebugActionAutoChase;

  /// No description provided for @memoryToolDebugActionCopyAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制地址'**
  String get memoryToolDebugActionCopyAddress;

  /// No description provided for @memoryToolDebugActionBrowseHitPointer.
  ///
  /// In zh, this message translates to:
  /// **'浏览该命中指针'**
  String get memoryToolDebugActionBrowseHitPointer;

  /// No description provided for @memoryToolDebugActionCopyModuleOffset.
  ///
  /// In zh, this message translates to:
  /// **'复制模块偏移'**
  String get memoryToolDebugActionCopyModuleOffset;

  /// No description provided for @memoryToolDebugActionCopyInstruction.
  ///
  /// In zh, this message translates to:
  /// **'复制指令'**
  String get memoryToolDebugActionCopyInstruction;

  /// No description provided for @memoryToolDebugActionCopyRewrite.
  ///
  /// In zh, this message translates to:
  /// **'复制改写文本'**
  String get memoryToolDebugActionCopyRewrite;

  /// No description provided for @memoryToolResultActionAddWatch.
  ///
  /// In zh, this message translates to:
  /// **'加入监视列表'**
  String get memoryToolResultActionAddWatch;

  /// No description provided for @memoryToolResultActionAddWatchHint.
  ///
  /// In zh, this message translates to:
  /// **'把当前结果加入监视区，后续持续查看变化。'**
  String get memoryToolResultActionAddWatchHint;

  /// No description provided for @memoryToolResultActionFreeze.
  ///
  /// In zh, this message translates to:
  /// **'加入冻结队列'**
  String get memoryToolResultActionFreeze;

  /// No description provided for @memoryToolResultActionFreezeHint.
  ///
  /// In zh, this message translates to:
  /// **'为后续冻结和保持数值稳定预留入口。'**
  String get memoryToolResultActionFreezeHint;

  /// No description provided for @memoryToolSavedEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无暂存数据'**
  String get memoryToolSavedEmpty;

  /// No description provided for @memoryToolResultCalculatorTitle.
  ///
  /// In zh, this message translates to:
  /// **'偏移 / 异或'**
  String get memoryToolResultCalculatorTitle;

  /// No description provided for @memoryToolResultCalculatorSummary.
  ///
  /// In zh, this message translates to:
  /// **'已选 {selectedCount} 项，可计算 {pairCount} 组'**
  String memoryToolResultCalculatorSummary(
    Object selectedCount,
    Object pairCount,
  );

  /// No description provided for @memoryToolResultCalculatorNeedAtLeastTwo.
  ///
  /// In zh, this message translates to:
  /// **'至少选择 2 个整数结果。'**
  String get memoryToolResultCalculatorNeedAtLeastTwo;

  /// No description provided for @memoryToolResultCalculatorValues.
  ///
  /// In zh, this message translates to:
  /// **'值'**
  String get memoryToolResultCalculatorValues;

  /// No description provided for @memoryToolResultCalculatorCombinations.
  ///
  /// In zh, this message translates to:
  /// **'组合'**
  String get memoryToolResultCalculatorCombinations;

  /// No description provided for @memoryToolResultCalculatorOffset.
  ///
  /// In zh, this message translates to:
  /// **'偏移'**
  String get memoryToolResultCalculatorOffset;

  /// No description provided for @memoryToolResultCalculatorXor.
  ///
  /// In zh, this message translates to:
  /// **'异或'**
  String get memoryToolResultCalculatorXor;

  /// No description provided for @memoryToolAssemblyPreviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'汇编预览'**
  String get memoryToolAssemblyPreviewTitle;

  /// No description provided for @memoryToolAssemblyPreviewCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个地址'**
  String memoryToolAssemblyPreviewCount(int count);

  /// No description provided for @memoryToolAssemblyPreviewEmpty.
  ///
  /// In zh, this message translates to:
  /// **'没有可渲染的汇编'**
  String get memoryToolAssemblyPreviewEmpty;

  /// No description provided for @memoryToolResultSelectionDialogTitle.
  ///
  /// In zh, this message translates to:
  /// **'结果列表设置'**
  String get memoryToolResultSelectionDialogTitle;

  /// No description provided for @memoryToolResultSelectionSearchDescription.
  ///
  /// In zh, this message translates to:
  /// **'控制搜索页当前渲染数量，同时也是多选、保存、批量修改等操作的上限。'**
  String get memoryToolResultSelectionSearchDescription;

  /// No description provided for @memoryToolResultSelectionBrowseDescription.
  ///
  /// In zh, this message translates to:
  /// **'控制浏览页单次可选数量和分页统计，不会清空已经加载的内存结果。'**
  String get memoryToolResultSelectionBrowseDescription;

  /// No description provided for @memoryToolResultSelectionFieldLabel.
  ///
  /// In zh, this message translates to:
  /// **'数量上限'**
  String get memoryToolResultSelectionFieldLabel;

  /// No description provided for @memoryToolResultSelectionHelperText.
  ///
  /// In zh, this message translates to:
  /// **'建议 50 - 200，数值越大，列表渲染和批量操作越重。'**
  String get memoryToolResultSelectionHelperText;

  /// No description provided for @memoryToolResultSelectionPresetLabel.
  ///
  /// In zh, this message translates to:
  /// **'快速选择'**
  String get memoryToolResultSelectionPresetLabel;

  /// No description provided for @memoryToolResultSelectionUnit.
  ///
  /// In zh, this message translates to:
  /// **'项'**
  String get memoryToolResultSelectionUnit;

  /// No description provided for @memoryToolResultSelectionRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入大于 0 的整数'**
  String get memoryToolResultSelectionRequired;

  /// No description provided for @memoryToolResultSelectionInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入大于 0 的整数'**
  String get memoryToolResultSelectionInvalid;

  /// No description provided for @memoryToolResultSelectionCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前值：{count} 项'**
  String memoryToolResultSelectionCurrent(int count);

  /// No description provided for @memoryToolTargetProcess.
  ///
  /// In zh, this message translates to:
  /// **'目标进程'**
  String get memoryToolTargetProcess;

  /// No description provided for @memoryToolValidationValueRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先输入搜索值。'**
  String get memoryToolValidationValueRequired;

  /// No description provided for @memoryToolValidationBytesInvalid.
  ///
  /// In zh, this message translates to:
  /// **'字节数组格式不正确，请输入偶数位十六进制，例如 12 34 AB。'**
  String get memoryToolValidationBytesInvalid;

  /// No description provided for @memoryToolValidationIntegerInvalid.
  ///
  /// In zh, this message translates to:
  /// **'整数类型只能输入整数值。'**
  String get memoryToolValidationIntegerInvalid;

  /// No description provided for @memoryToolValidationIntegerOutOfRange.
  ///
  /// In zh, this message translates to:
  /// **'整数值超出当前类型可搜索的范围。'**
  String get memoryToolValidationIntegerOutOfRange;

  /// No description provided for @memoryToolValidationDecimalInvalid.
  ///
  /// In zh, this message translates to:
  /// **'小数类型请输入有效的数字。'**
  String get memoryToolValidationDecimalInvalid;

  /// No description provided for @memoryToolValidationGroupInvalid.
  ///
  /// In zh, this message translates to:
  /// **'联合搜索格式错误，例：i32:100;i32:200::32'**
  String get memoryToolValidationGroupInvalid;

  /// No description provided for @memoryToolValidationGroupMissingWindow.
  ///
  /// In zh, this message translates to:
  /// **'联合搜索缺少 ::window，例：i32:100;i32:200::32'**
  String get memoryToolValidationGroupMissingWindow;

  /// No description provided for @memoryToolValidationGroupInvalidWindow.
  ///
  /// In zh, this message translates to:
  /// **'联合搜索 window 必须是大于 0 的整数。'**
  String get memoryToolValidationGroupInvalidWindow;

  /// No description provided for @memoryToolValidationGroupWindowTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'联合搜索 window 最大支持 4096 字节。'**
  String get memoryToolValidationGroupWindowTooLarge;

  /// No description provided for @memoryToolValidationGroupTooFewConditions.
  ///
  /// In zh, this message translates to:
  /// **'联合搜索至少需要两个条件。'**
  String get memoryToolValidationGroupTooFewConditions;

  /// No description provided for @memoryToolValidationTypeUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前搜索类型尚未接入扫描内核。'**
  String get memoryToolValidationTypeUnsupported;

  /// No description provided for @memoryToolProcessTerminatedTitle.
  ///
  /// In zh, this message translates to:
  /// **'目标进程已退出'**
  String get memoryToolProcessTerminatedTitle;

  /// No description provided for @memoryToolProcessTerminatedDescription.
  ///
  /// In zh, this message translates to:
  /// **'当前选中的目标进程已经关闭，搜索会话和选择状态已被终止。请重新选择进程后再继续操作。'**
  String get memoryToolProcessTerminatedDescription;

  /// No description provided for @memoryToolProcessTerminatedAction.
  ///
  /// In zh, this message translates to:
  /// **'我知道了'**
  String get memoryToolProcessTerminatedAction;

  /// No description provided for @create.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get create;

  /// No description provided for @createScript.
  ///
  /// In zh, this message translates to:
  /// **'创建脚本'**
  String get createScript;

  /// No description provided for @scriptName.
  ///
  /// In zh, this message translates to:
  /// **'脚本名称'**
  String get scriptName;

  /// No description provided for @newScript.
  ///
  /// In zh, this message translates to:
  /// **'新脚本'**
  String get newScript;

  /// No description provided for @createSuccess.
  ///
  /// In zh, this message translates to:
  /// **'创建成功'**
  String get createSuccess;

  /// No description provided for @createFailed.
  ///
  /// In zh, this message translates to:
  /// **'创建失败'**
  String get createFailed;

  /// No description provided for @importSuccess.
  ///
  /// In zh, this message translates to:
  /// **'导入成功'**
  String get importSuccess;

  /// No description provided for @importFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败'**
  String get importFailed;

  /// No description provided for @shareSuccess.
  ///
  /// In zh, this message translates to:
  /// **'分享成功'**
  String get shareSuccess;

  /// No description provided for @shareFailed.
  ///
  /// In zh, this message translates to:
  /// **'分享失败'**
  String get shareFailed;

  /// No description provided for @deleteScriptHint.
  ///
  /// In zh, this message translates to:
  /// **'确认删除此脚本？'**
  String get deleteScriptHint;

  /// No description provided for @deleteSuccess.
  ///
  /// In zh, this message translates to:
  /// **'删除成功'**
  String get deleteSuccess;

  /// No description provided for @deleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败'**
  String get deleteFailed;

  /// No description provided for @aiBuiltinLoginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录沐雪'**
  String get aiBuiltinLoginTitle;

  /// No description provided for @aiBuiltinLoginDesktopUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'内置浏览器仅在 Android 上可用。请用系统浏览器登录后，回到这里手动填写 API Key。'**
  String get aiBuiltinLoginDesktopUnsupported;

  /// No description provided for @aiBuiltinOpenSite.
  ///
  /// In zh, this message translates to:
  /// **'打开登录页'**
  String get aiBuiltinOpenSite;

  /// No description provided for @aiBuiltinLoginGuideTitle.
  ///
  /// In zh, this message translates to:
  /// **'在这里完成注册或登录'**
  String get aiBuiltinLoginGuideTitle;

  /// No description provided for @aiBuiltinLoginGuideBody.
  ///
  /// In zh, this message translates to:
  /// **'邮箱仅支持 QQ / Gmail / 163；需要保证账号内有额度；已有账号可直接登录。'**
  String get aiBuiltinLoginGuideBody;

  /// No description provided for @aiBuiltinLoginDetected.
  ///
  /// In zh, this message translates to:
  /// **'已获取登录状态，正在读取分组'**
  String get aiBuiltinLoginDetected;

  /// No description provided for @aiBuiltinCreating.
  ///
  /// In zh, this message translates to:
  /// **'正在创建密钥'**
  String get aiBuiltinCreating;

  /// No description provided for @aiBuiltinLoginDoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'密钥已写入内置配置'**
  String get aiBuiltinLoginDoneTitle;

  /// No description provided for @aiBuiltinLoginFailedTitle.
  ///
  /// In zh, this message translates to:
  /// **'操作未完成'**
  String get aiBuiltinLoginFailedTitle;

  /// No description provided for @aiBuiltinLoginLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'页面加载失败'**
  String get aiBuiltinLoginLoadFailed;

  /// No description provided for @aiBuiltinLoginLoadTimeout.
  ///
  /// In zh, this message translates to:
  /// **'页面加载超时，请检查网络后重试'**
  String get aiBuiltinLoginLoadTimeout;

  /// No description provided for @aiBuiltinRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get aiBuiltinRetry;

  /// No description provided for @aiBuiltinReload.
  ///
  /// In zh, this message translates to:
  /// **'刷新页面'**
  String get aiBuiltinReload;

  /// No description provided for @aiBuiltinCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get aiBuiltinCancel;

  /// No description provided for @aiBuiltinContinue.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get aiBuiltinContinue;

  /// No description provided for @aiBuiltinPlatformTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择模型厂商'**
  String get aiBuiltinPlatformTitle;

  /// No description provided for @aiBuiltinPlatformSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索厂商'**
  String get aiBuiltinPlatformSearchHint;

  /// No description provided for @aiBuiltinPlatformEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无可选厂商，可手动填写 Key'**
  String get aiBuiltinPlatformEmpty;

  /// No description provided for @aiBuiltinPlatformMeta.
  ///
  /// In zh, this message translates to:
  /// **'{groups} 个分组 · {models} 个模型'**
  String aiBuiltinPlatformMeta(int groups, int models);

  /// No description provided for @aiBuiltinGroupTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择分组'**
  String get aiBuiltinGroupTitle;

  /// No description provided for @aiBuiltinGroupSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索分组'**
  String get aiBuiltinGroupSearchHint;

  /// No description provided for @aiBuiltinGroupEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无可选分组，可返回换一个厂商'**
  String get aiBuiltinGroupEmpty;

  /// No description provided for @aiBuiltinMonitorHint.
  ///
  /// In zh, this message translates to:
  /// **'分组稳定性差别很大，建议先看渠道状态，选绿色（在线）节点最多的分组。'**
  String get aiBuiltinMonitorHint;

  /// No description provided for @aiBuiltinMonitorOpen.
  ///
  /// In zh, this message translates to:
  /// **'查看渠道状态'**
  String get aiBuiltinMonitorOpen;

  /// No description provided for @aiBuiltinGroupExclusive.
  ///
  /// In zh, this message translates to:
  /// **'专属'**
  String get aiBuiltinGroupExclusive;

  /// No description provided for @aiBuiltinGroupMeta.
  ///
  /// In zh, this message translates to:
  /// **'倍率 x{rate} · {count} 个模型'**
  String aiBuiltinGroupMeta(String rate, int count);

  /// No description provided for @aiBuiltinModelTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择模型'**
  String get aiBuiltinModelTitle;

  /// No description provided for @aiBuiltinModelSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索模型'**
  String get aiBuiltinModelSearchHint;

  /// No description provided for @aiBuiltinModelEmpty.
  ///
  /// In zh, this message translates to:
  /// **'该分组下没有可选模型，可返回换一个分组'**
  String get aiBuiltinModelEmpty;

  /// No description provided for @aiBuiltinCopyKey.
  ///
  /// In zh, this message translates to:
  /// **'复制密钥'**
  String get aiBuiltinCopyKey;

  /// No description provided for @aiBuiltinKeyCopied.
  ///
  /// In zh, this message translates to:
  /// **'密钥已复制'**
  String get aiBuiltinKeyCopied;

  /// No description provided for @aiBuiltinFinish.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get aiBuiltinFinish;

  /// No description provided for @aiBuiltinCreateInWeb.
  ///
  /// In zh, this message translates to:
  /// **'在网页中手动创建'**
  String get aiBuiltinCreateInWeb;

  /// No description provided for @aiBuiltinWalletTitle.
  ///
  /// In zh, this message translates to:
  /// **'账户额度'**
  String get aiBuiltinWalletTitle;

  /// No description provided for @aiBuiltinWalletBalance.
  ///
  /// In zh, this message translates to:
  /// **'当前额度'**
  String get aiBuiltinWalletBalance;

  /// No description provided for @aiBuiltinWalletLow.
  ///
  /// In zh, this message translates to:
  /// **'额度偏低，建议先充值，否则调用会很快失败。'**
  String get aiBuiltinWalletLow;

  /// No description provided for @aiBuiltinWalletGetCredit.
  ///
  /// In zh, this message translates to:
  /// **'获取额度'**
  String get aiBuiltinWalletGetCredit;

  /// No description provided for @aiBuiltinWalletRedeem.
  ///
  /// In zh, this message translates to:
  /// **'兑换码兑换'**
  String get aiBuiltinWalletRedeem;

  /// No description provided for @aiBuiltinWalletRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新额度'**
  String get aiBuiltinWalletRefresh;

  /// No description provided for @aiBuiltinWalletFailed.
  ///
  /// In zh, this message translates to:
  /// **'额度获取失败'**
  String get aiBuiltinWalletFailed;

  /// No description provided for @aiBuiltinWalletRelogin.
  ///
  /// In zh, this message translates to:
  /// **'重新登录'**
  String get aiBuiltinWalletRelogin;

  /// No description provided for @aiBuiltinWalletRedeemTitle.
  ///
  /// In zh, this message translates to:
  /// **'兑换码兑换'**
  String get aiBuiltinWalletRedeemTitle;

  /// No description provided for @aiBuiltinWalletRedeemHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入兑换码'**
  String get aiBuiltinWalletRedeemHint;

  /// No description provided for @aiBuiltinWalletRedeemConfirm.
  ///
  /// In zh, this message translates to:
  /// **'兑换'**
  String get aiBuiltinWalletRedeemConfirm;

  /// No description provided for @aiBuiltinWalletRedeemSuccess.
  ///
  /// In zh, this message translates to:
  /// **'兑换成功，额度已刷新'**
  String get aiBuiltinWalletRedeemSuccess;

  /// No description provided for @aiBuiltinWalletRedeemFailed.
  ///
  /// In zh, this message translates to:
  /// **'兑换失败：{message}'**
  String aiBuiltinWalletRedeemFailed(String message);

  /// 跳转到内置服务站点获取 API Key
  ///
  /// In zh, this message translates to:
  /// **'获取 Key'**
  String get aiConfigGetKey;

  /// 内置配置提示条上的主按钮：进入内置登录页自动获取 Key
  ///
  /// In zh, this message translates to:
  /// **'网页一键获取'**
  String get aiBuiltinGetKey;

  /// 内置配置尚未绑定分组时的展示
  ///
  /// In zh, this message translates to:
  /// **'分组：未绑定'**
  String get aiBuiltinGroupUnbound;

  /// 内置配置已绑定分组的展示
  ///
  /// In zh, this message translates to:
  /// **'分组：{name}'**
  String aiBuiltinCurrentGroup(String name);

  /// 内置配置里把已绑定的密钥换到另一个分组
  ///
  /// In zh, this message translates to:
  /// **'更换分组'**
  String get aiBuiltinChangeGroup;

  /// 没有登录态或没有密钥时点更换分组的提示
  ///
  /// In zh, this message translates to:
  /// **'请先获取 Key 后再更换分组'**
  String get aiBuiltinChangeGroupNoKey;

  /// 更换分组成功且模型仍可用时的提示
  ///
  /// In zh, this message translates to:
  /// **'已切换到 {name}'**
  String aiBuiltinChangeGroupSuccess(String name);

  /// 更换分组成功但当前模型不在新分组里时的提示
  ///
  /// In zh, this message translates to:
  /// **'已切换到 {name}，请重新选择模型'**
  String aiBuiltinChangeGroupNeedModel(String name);

  /// 更换分组失败的兜底提示
  ///
  /// In zh, this message translates to:
  /// **'更换分组失败：{message}'**
  String aiBuiltinChangeGroupFailed(String message);

  /// No description provided for @aiCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get aiCancel;

  /// 聊天输入框工具条与提示词弹层的标题
  ///
  /// In zh, this message translates to:
  /// **'常用提示词'**
  String get chatPromptTitle;

  /// 提示词弹层里新增一条提示词
  ///
  /// In zh, this message translates to:
  /// **'新建提示词'**
  String get chatPromptAdd;

  /// 编辑已有提示词
  ///
  /// In zh, this message translates to:
  /// **'编辑提示词'**
  String get chatPromptEdit;

  /// 删除提示词的菜单项与确认标题
  ///
  /// In zh, this message translates to:
  /// **'删除提示词'**
  String get chatPromptDelete;

  /// 删除提示词的二次确认文案
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」吗？'**
  String chatPromptDeleteConfirm(String name);

  /// 把提示词插入输入框的按钮提示
  ///
  /// In zh, this message translates to:
  /// **'插入'**
  String get chatPromptInsert;

  /// 提示词列表为空时的占位文案
  ///
  /// In zh, this message translates to:
  /// **'还没有常用提示词，点右上角 + 新建一条'**
  String get chatPromptEmpty;

  /// 首次读取提示词尚未完成时的占位文案
  ///
  /// In zh, this message translates to:
  /// **'正在读取提示词…'**
  String get chatPromptLoading;

  /// 提示词保存成功的提示
  ///
  /// In zh, this message translates to:
  /// **'提示词已保存'**
  String get chatPromptSaved;

  /// 提示词删除成功的提示
  ///
  /// In zh, this message translates to:
  /// **'提示词已删除'**
  String get chatPromptDeleted;

  /// 提示词编辑器的标题输入框标签
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get chatPromptName;

  /// 提示词标题输入框的占位提示
  ///
  /// In zh, this message translates to:
  /// **'可选，不填则取正文首行'**
  String get chatPromptNameHint;

  /// 提示词编辑器正文输入框标签
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get chatPromptContent;

  /// 提示词正文输入框的占位提示
  ///
  /// In zh, this message translates to:
  /// **'输入要复用的提示词内容'**
  String get chatPromptContentHint;

  /// 正文为空时编辑器报错
  ///
  /// In zh, this message translates to:
  /// **'请填写提示词内容'**
  String get chatPromptContentRequired;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
