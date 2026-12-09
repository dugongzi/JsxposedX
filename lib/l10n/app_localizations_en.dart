// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'JSXPOSEDX';

  @override
  String get desktopNavDeviceConnection => 'Device Connection';

  @override
  String get desktopNavWorkbench => 'Workbench';

  @override
  String get desktopNavSettings => 'Settings';

  @override
  String get desktopThemeSwitchToLight => 'Light Mode';

  @override
  String get desktopThemeSwitchToDark => 'Dark Mode';

  @override
  String get desktopFeatureTodo => 'Feature coming soon';

  @override
  String get desktopUpdateCheck => 'Check for Updates';

  @override
  String get desktopUpdateCheckDescription =>
      'Check whether a new JsxposedX version is available';

  @override
  String desktopCurrentVersion(String version, String buildNumber) {
    return 'Current version $version ($buildNumber)';
  }

  @override
  String get desktopUpdateLatest => 'You\'re up to date';

  @override
  String get desktopUpdateCheckFailed =>
      'Failed to check for updates. Try again later.';

  @override
  String get desktopConnectionConnected => 'Connected';

  @override
  String get homeDesktopCardTitle => 'PC Connection';

  @override
  String get homeDesktopCardDisconnected => 'Waiting for desktop connection';

  @override
  String homeDesktopCardDeviceCount(int count) {
    return '$count device(s)';
  }

  @override
  String get desktopConnectionConnecting => 'Connecting…';

  @override
  String get desktopConnectionDisconnected => 'Disconnected';

  @override
  String desktopConnectionAdbActive(String device) {
    return 'Connected to $device via ADB';
  }

  @override
  String get desktopConnectionConnect => 'Connect';

  @override
  String get desktopConnectionDisconnect => 'Disconnect';

  @override
  String get desktopConnectionAddressHint => 'Phone address';

  @override
  String get desktopConnectionAdb => 'ADB';

  @override
  String get desktopConnectionWifi => 'Wi-Fi';

  @override
  String get desktopConnectionRefresh => 'Refresh devices';

  @override
  String get desktopConnectionDeviceUnauthorized =>
      'Device unauthorized. Allow USB debugging on the phone.';

  @override
  String get desktopDeviceListTitle => 'Devices';

  @override
  String get desktopDeviceListEmpty =>
      'No devices found. Connect a phone or tap refresh.';

  @override
  String get desktopConnectionPairAddressHint =>
      'Pairing address, e.g. 192.168.1.2:37099';

  @override
  String get desktopConnectionPairCodeHint => 'Pairing code';

  @override
  String get desktopConnectionPair => 'Pair';

  @override
  String get desktopConnectionAdbAddressHint =>
      'Connection address, e.g. 192.168.1.2:5555';

  @override
  String get desktopConnectionAdbConnect => 'Connect ADB';

  @override
  String get desktopConnectionAdbSettings => 'ADB Settings';

  @override
  String get desktopConnectionConfigureAdb =>
      'Configure ADB Pairing & Wireless';

  @override
  String get desktopConnectionConnectAdb => 'Connect via ADB';

  @override
  String get desktopConnectionConnectWifi => 'Connect via Wi-Fi';

  @override
  String get desktopConnectionPairSection => 'Wireless Debugging Pairing';

  @override
  String get desktopConnectionWirelessSection => 'Wireless Connection';

  @override
  String get desktopConnectionPairNextStep =>
      'Pairing succeeded. Pairing alone does not add the device to the list. Find the IP address and port on the phone\'s Wireless debugging screen, enter it below, then select Connect ADB. The connection port is usually different from the pairing port.';

  @override
  String get desktopSettingsAppearance => 'Appearance';

  @override
  String get desktopSettingsColorTheme => 'Color theme';

  @override
  String get desktopSettingsThemeDark => 'Dark';

  @override
  String get desktopSettingsThemeLight => 'Light';

  @override
  String get desktopSettingsDisplayLanguage => 'Display language';

  @override
  String get desktopSettingsApplication => 'Application';

  @override
  String get desktopSettingsCommunity => 'Community';

  @override
  String get desktopSettingsCommunityDescription =>
      'Get tutorials and community support';

  @override
  String get desktopSettingsCommunityForum => 'Muxue AI';

  @override
  String get desktopSettingsOfficialMirror => 'Official Mirror';

  @override
  String get desktopSettingsJoinDiscord => 'Join Discord';

  @override
  String get desktopSettingsJoinQQGroup => 'Join QQ Group';

  @override
  String get desktopSettingsTargetRange => 'Target Range';

  @override
  String get desktopSettingsFollowAuthor => 'Follow the Author';

  @override
  String get desktopSettingsMorePlatforms => 'More platforms';

  @override
  String get desktopSettingsAbout => 'About';

  @override
  String get desktopSettingsOfficialSite => 'Site';

  @override
  String get desktopSettingsOfficialSiteHint => 'Latest tutorials';

  @override
  String get desktopSettingsRepository => 'Repository';

  @override
  String get desktopSettingsWechat => 'WeChat Channel';

  @override
  String get desktopDeviceDefaultName => 'Android device';

  @override
  String desktopDeviceSummary(String manufacturer, String api, String abi) {
    return '$manufacturer · API $api · $abi';
  }

  @override
  String get desktopDeviceCapabilities => 'Capabilities';

  @override
  String get desktopExplorerTitle => 'EXPLORER';

  @override
  String get desktopExplorerNewScript => 'New script';

  @override
  String get desktopExplorerLocalScripts => 'Local scripts';

  @override
  String get desktopExplorerDescription =>
      'Scripts are stored locally and run on the selected device.';

  @override
  String get desktopExplorerFridaScripts => 'Frida scripts';

  @override
  String get desktopExplorerXposedScripts => 'Xposed scripts';

  @override
  String get desktopExplorerNoScripts => 'No scripts yet';

  @override
  String get desktopEditorSaveAndRun => 'Save and run (Ctrl/Cmd+S)';

  @override
  String get desktopEditorRunning => 'Saved and running on device';

  @override
  String get desktopEditorRestartApp => 'Restart the target app after saving';

  @override
  String get desktopEditorRunScript => 'Run this script on device';

  @override
  String get desktopEditorOptions => 'Script settings';

  @override
  String get desktopEditorUntitled => 'No script selected';

  @override
  String get desktopEditorLoadFailed => 'Failed to read script';

  @override
  String get desktopEditorCreateScript => 'Create or open a local script';

  @override
  String get desktopEditorConnectDevice => 'Connect a device to start';

  @override
  String get desktopEditorDescription =>
      'Scripts stay on PC and sync to the selected device for execution.';

  @override
  String get desktopOutputTitle => 'OUTPUT';

  @override
  String get desktopOutputEmpty =>
      'Runtime logs will appear here in real time.';

  @override
  String desktopOutputRequestCompleted(String requestId) {
    return 'Request $requestId completed';
  }

  @override
  String get desktopOutputExpand => 'Expand output panel';

  @override
  String get desktopOutputCollapse => 'Collapse output panel';

  @override
  String get desktopShellHint => 'Enter shell command… (↑ for history)';

  @override
  String get desktopShellSuTooltip => 'Run with su (root)';

  @override
  String get desktopShellRunTooltip => 'Run command';

  @override
  String get desktopShellStatusNoDevice =>
      'No device connected, cannot run command';

  @override
  String get desktopShellDisconnected => 'Connection to device lost';

  @override
  String get desktopShellSessionClosed => 'Session closed';

  @override
  String get desktopConsoleLogs => 'Logs';

  @override
  String get desktopConsoleTerminal => 'Terminal';

  @override
  String get desktopStatusNoDevice => 'No device';

  @override
  String get desktopStatusQuickConnect => 'Refresh and auto-connect';

  @override
  String get desktopStatusConnecting => 'Connecting…';

  @override
  String desktopStatusDeviceInfo(String api, String abi) {
    return 'API $api · $abi';
  }

  @override
  String get appSubtitle =>
      'Cross-platform Hook debugging tool based on Xposed Frida';

  @override
  String get home => 'Home';

  @override
  String get project => 'Project';

  @override
  String get repository => 'Repository';

  @override
  String get news => 'News';

  @override
  String get star => 'Star';

  @override
  String get repositoryAccountInfo => 'Account Info';

  @override
  String get repositoryTokenLogin => 'Token Login';

  @override
  String get repositoryReplaceToken => 'Replace Token';

  @override
  String get repositoryTokenHint => 'Enter token';

  @override
  String get repositoryTokenEmpty => 'Token cannot be empty';

  @override
  String get repositoryVerifyAndLogin => 'Verify & Login';

  @override
  String get repositoryTokenLoginSuccess => 'Token login successful';

  @override
  String get repositoryTokenInvalid => 'Invalid or expired token';

  @override
  String get repositoryUnnamedUser => 'Unnamed User';

  @override
  String get repositoryMxid => 'MXID';

  @override
  String get repositoryVip => 'VIP';

  @override
  String get repositoryVipActive => 'Active';

  @override
  String get repositoryVipInactive => 'Inactive';

  @override
  String get repositoryFavoriteLoginRequired => 'Login Required';

  @override
  String get repositoryFavoriteLoginHint => 'Log in to view your favorites';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get chinese => '简体中文';

  @override
  String get english => 'English';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get refresh => 'Refresh';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading...';

  @override
  String get success => 'Success';

  @override
  String get error => 'Error';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get hookStatus => 'Hook Status';

  @override
  String get hookEnabled => 'Hook Enabled';

  @override
  String get hookDisabled => 'Hook Disabled';

  @override
  String get moduleInfo => 'Module Info';

  @override
  String get version => 'Version';

  @override
  String get about => 'About';

  @override
  String get disclaimer => 'Disclaimer';

  @override
  String get disclaimerSubtitle =>
      'Legal use, AI output, and responsibility terms';

  @override
  String get disclaimerDialogIntro =>
      'The following content is extracted from the project README. Continued use of this project means you have read and agreed to this statement.';

  @override
  String get disclaimerLegalTitle => 'Legal Use';

  @override
  String get disclaimerLegalBody =>
      'This project is an open source technical research tool and may only be used for lawful purposes such as software debugging, program analysis, memory mechanism learning, development testing, and authorized environment research. It is published to promote technical exchange and learning, and does not target any specific game, platform, software, or online service. It provides no support for cheating, bypassing protections, or illegal use guidance.';

  @override
  String get disclaimerProhibitedTitle => 'Prohibited Use';

  @override
  String get disclaimerProhibitedBody =>
      'Do not use this project for online game cheating, plug-in creation, automated violations, interference with servers or clients, unauthorized modification of third-party program data, undermining fair competition, or any purpose that violates laws, regulations, or platform rules.';

  @override
  String get disclaimerResponsibilityTitle => 'Responsibility';

  @override
  String get disclaimerResponsibilityBody =>
      'Users must ensure their use complies with local laws, regulations, and relevant service terms. Any direct or indirect consequences arising from use, distribution, or secondary development of this project are borne by the user and are unrelated to the author.';

  @override
  String get disclaimerAiTitle => 'AI Feature Notice';

  @override
  String get disclaimerAiBody =>
      'The built-in AI features are only general assistance modules for data analysis, content explanation, result filtering, information organization, operation guidance, learning, and research. AI output may contain errors, omissions, or may not apply to specific scenarios. It is for reference only, and users must make their own judgments and bear final responsibility.';

  @override
  String get community => 'Community';

  @override
  String get officialCommunity => 'Get tutorials and community support';

  @override
  String get forum => 'Forum';

  @override
  String get visitForum => 'Visit Muxue AI';

  @override
  String get joinDiscord => 'Join Discord';

  @override
  String get joinQQGroup => 'Join QQ Group';

  @override
  String get targetRange => 'Target Range';

  @override
  String get followAuthor => 'Follow the Author';

  @override
  String get creatorPlatforms => 'Get Tutorials';

  @override
  String get morePlatforms => 'More Platforms';

  @override
  String pageNotFound(String error) {
    return 'Page Not Found: $error';
  }

  @override
  String get backToHome => 'Back to Home';

  @override
  String get retry => 'Retry';

  @override
  String get loadFailedMessage => 'Load failed, please retry';

  @override
  String get activated => 'Activated';

  @override
  String get notActivated => 'Not Activated';

  @override
  String get fridaPartial => 'Partial';

  @override
  String get fridaGlobal => 'Global';

  @override
  String get fridaUnknown => 'Unknown';

  @override
  String get fridaNotInstalledShort => 'Not installed';

  @override
  String get fridaInitAbnormal => 'Initialization error';

  @override
  String get fridaStatusEnabled => 'Enabled';

  @override
  String get fridaStatusDisabled => 'Disabled';

  @override
  String get fridaTargetDisabled => 'Target disabled';

  @override
  String get fridaEffective => 'Active';

  @override
  String get zygiskFridaModuleNotInstalled =>
      'Zygisk Frida module is not installed';

  @override
  String get systemVersion => 'System Version';

  @override
  String get sdkVersion => 'SDK Version';

  @override
  String get deviceModel => 'Device Model';

  @override
  String get systemStorage => 'System Storage';

  @override
  String get cpuArchitecture => 'CPU Architecture';

  @override
  String get frameworkPackageName => 'Framework Package Name';

  @override
  String get copy => 'Copy';

  @override
  String get selectAll => 'Select All';

  @override
  String get cut => 'Cut';

  @override
  String get paste => 'Paste';

  @override
  String get comment => 'Comment';

  @override
  String get codeCopied => 'Code copied to clipboard';

  @override
  String get totalStorage => 'Total';

  @override
  String get available => 'Available';

  @override
  String get softwareIcon => 'Software Icon';

  @override
  String get needRootPermission => 'You must grant Root permission';

  @override
  String get pleaseActivateXposed => 'Please activate Xposed first';

  @override
  String get initFrida => 'Initialize Frida';

  @override
  String get homeTitleAI => 'AI';

  @override
  String get homeTitleRoot => 'Root';

  @override
  String get homeTitleXposed => 'Xposed';

  @override
  String get homeTitleFrida => 'Frida';

  @override
  String get themeColor => 'Theme Color';

  @override
  String get selectThemeColor => 'Select Theme Color';

  @override
  String get aiConfig => 'AI Configuration';

  @override
  String get aiConfigTitle => 'AI Settings';

  @override
  String get aiBaseUrl => 'API Base URL';

  @override
  String get aiBaseUrlHint => 'Enter API Base URL';

  @override
  String get aiApiKeyHint => 'Enter API Key';

  @override
  String get aiMaxTokens => 'Max Tokens';

  @override
  String get aiMaxTokensHint => 'Enter maximum tokens';

  @override
  String get aiModelName => 'Model Name';

  @override
  String get aiModelNameHint => 'Enter model name';

  @override
  String get aiTemperature => 'Temperature';

  @override
  String get aiMemoryRounds => 'Memory Rounds';

  @override
  String cannotBeEmpty(Object field) {
    return '$field cannot be empty';
  }

  @override
  String get saveSuccess => 'Save Success';

  @override
  String get test => 'Test';

  @override
  String get selectApp => 'Select App';

  @override
  String get showSystemApps => 'Show System Apps';

  @override
  String get searchAppsPlaceholder => 'Global search app name or package...';

  @override
  String loadedCount(int loaded, int total) {
    return 'Loaded: $loaded / Match: $total';
  }

  @override
  String get systemAppLabel => 'System';

  @override
  String alreadySelected(Object name) {
    return 'Selected: $name';
  }

  @override
  String get notice => 'Notice';

  @override
  String get updateAvailableTitle => 'New Version Available';

  @override
  String get updateContentTitle => 'What\'s New';

  @override
  String get updateNow => 'Update Now';

  @override
  String get updateContentFallback =>
      '• Fix known issues\n• Improve user experience\n• Enhance app performance';

  @override
  String get noRelatedApps => 'No related apps found';

  @override
  String get projectListEmpty =>
      'No projects yet, create one from the home page';

  @override
  String projectLoadFailed(Object error) {
    return 'Load failed: $error';
  }

  @override
  String get confirmDelete => 'Confirm delete?';

  @override
  String get xposedProject => 'Xposed Project';

  @override
  String get fridaProject => 'Frida Project';

  @override
  String get quickFunctions => 'Quick Functions';

  @override
  String get aiReverse => 'AI Cracker';

  @override
  String get qfPageTitle => 'Quick Functions';

  @override
  String get qfSectionBasic => 'Basic';

  @override
  String get qfSectionEnv => 'Environment';

  @override
  String get qfSectionCrypto => 'Crypto Analysis';

  @override
  String get qfRemoveDialogs => 'Remove Dialogs';

  @override
  String get qfRemoveScreenshotDetection =>
      'Bypass Screenshot/Recording Detection';

  @override
  String get qfRemoveCaptureDetection => 'Bypass Capture Detection';

  @override
  String get qfInjectTip => 'Injection Tip';

  @override
  String get qfModifiedVersion => 'Remove Updates';

  @override
  String get qfHideXposed => 'Hide Xposed';

  @override
  String get qfHideRoot => 'Hide Root';

  @override
  String get qfHideApps => 'Hide App List';

  @override
  String get qfAlgorithmicTracking => 'Algorithm Tracking';

  @override
  String get keywordManagement => 'Keyword Management';

  @override
  String get addKeyword => 'Add Keyword';

  @override
  String get keywordPlaceholder => 'Enter keyword...';

  @override
  String get noKeywords => 'No keywords';

  @override
  String get noData => 'No data';

  @override
  String get encrypt => 'Encrypt';

  @override
  String get decrypt => 'Decrypt';

  @override
  String get detailInfo => 'Detail Info';

  @override
  String get inputLabel => 'Input';

  @override
  String get outputLabel => 'Output';

  @override
  String get algorithmLabel => 'Algorithm';

  @override
  String get keyLabel => 'Key';

  @override
  String get ivLabel => 'IV Vector';

  @override
  String get stackLabel => 'Stack';

  @override
  String get plaintextLabel => 'Plaintext';

  @override
  String get hexLabel => 'HEX';

  @override
  String get base64Label => 'Base64';

  @override
  String get fingerprintLabel => 'Fingerprint';

  @override
  String get clear => 'Clear';

  @override
  String get clearConfirm =>
      'Are you sure you want to clear all algorithm tracking logs? This action cannot be undone.';

  @override
  String get searchPlaceholder => 'Search algorithm, content or stack...';

  @override
  String get visualRulesTab => 'Visual Rules';

  @override
  String get codeSourceTab => 'Code Source';

  @override
  String get noVisualRules => 'No visual rules configured';

  @override
  String get addRuleBtn => 'Add Intercept Rule';

  @override
  String get ruleConfig => 'Rule Configuration';

  @override
  String get targetFingerprint => 'Target Fingerprint';

  @override
  String get interceptDirection => 'Intercept Direction';

  @override
  String get directionInput => 'Pre-encryption (Input)';

  @override
  String get directionOutput => 'Post-decryption (Output)';

  @override
  String get specifyAlgorithm => 'Specify Algorithm';

  @override
  String get anyAlgorithm => 'Any Algorithm (All)';

  @override
  String get replaceData => 'Replace With (Plaintext)';

  @override
  String get replaceDataHint => 'Enter the data you want to mutate...';

  @override
  String get aiNotActivated => 'AI not activated. Please configure AI model.';

  @override
  String get aiSwitchSession => 'Switch Session';

  @override
  String get aiNewSession => 'New Session';

  @override
  String get aiSessionName => 'Session Name';

  @override
  String get aiSessionNameHint => 'Enter session name...';

  @override
  String get aiDeleteHistory => 'Clear History';

  @override
  String get aiDeleteConfirmTitle => 'Confirm Delete';

  @override
  String get aiDeleteConfirmContent =>
      'This will permanently delete all chat history for this app. Are you sure?';

  @override
  String get aiIdentifying => 'Identifying...';

  @override
  String get aiGetInfo => 'Fetching info...';

  @override
  String get aiChatInputHint => 'Ask me anything...';

  @override
  String get aiReverseSessionInitializingHint =>
      'Reverse session is initializing…';

  @override
  String get aiReverseSessionInitFailedHint =>
      'Reverse session initialization failed. Sending is unavailable.';

  @override
  String get aiReverseSessionInitializingBanner =>
      'Reverse session is initializing. Sending is disabled until it completes.';

  @override
  String get aiReverseSessionInitFailedBanner =>
      'Reverse session initialization failed. Sending is currently unavailable.';

  @override
  String get aiStopGeneration => 'Stop generation';

  @override
  String get aiCompressContext => 'Compress context';

  @override
  String get aiContext => 'Context';

  @override
  String get aiContextTitle => 'Context';

  @override
  String get aiContextBudget => 'Context budget';

  @override
  String get aiContextUsage => 'Usage';

  @override
  String get aiContextMemoryEntries => 'Memory entries';

  @override
  String get aiContextHighWatermark => 'High watermark';

  @override
  String get aiContextHighWatermarkReached => 'Reached';

  @override
  String get aiContextHighWatermarkNotReached => 'Not reached';

  @override
  String get aiContextHighWatermarkAlert =>
      'Context is near its capacity limit; history was compacted automatically';

  @override
  String get aiContextRemaining => 'Remaining budget';

  @override
  String get aiContextLayers => 'Assembled layers';

  @override
  String get aiContextRecentRounds => 'Recent raw rounds';

  @override
  String get aiContextCheckpoint => 'Latest checkpoint';

  @override
  String get aiContextNoCheckpoint => 'No checkpoint yet';

  @override
  String get aiContextCheckpointTime => 'Updated at';

  @override
  String get aiContextCheckpointPrompt => 'Latest user input';

  @override
  String get aiContextCheckpointMode => 'Recovery mode';

  @override
  String get aiContextLastError => 'Last error';

  @override
  String get aiContextNoError => 'No error';

  @override
  String get aiContextMigration => 'Session migration';

  @override
  String get aiContextMigrationDone => 'Migrated from legacy session';

  @override
  String get aiContextMigrationNone =>
      'This session already uses the new structure';

  @override
  String get aiContextCompression => 'Compression';

  @override
  String get aiContextCompactReasonBudget => 'Budget limit reached';

  @override
  String get aiContextCompactReasonManual => 'Manual compression';

  @override
  String get aiContextCompactReasonNone => 'No compression';

  @override
  String get aiContextToolTrace => 'Tool trace';

  @override
  String get aiContextToolTracePending => 'Pending tool phase exists';

  @override
  String get aiContextToolTraceClear => 'Tool chain is complete';

  @override
  String get aiContextMemory => 'Structured summary';

  @override
  String get aiContextGoals => 'User goals';

  @override
  String get aiContextFacts => 'Confirmed facts';

  @override
  String get aiContextHypotheses => 'Open hypotheses';

  @override
  String get aiContextFindings => 'Tool findings';

  @override
  String get aiContextTaskCurrent => 'Current step';

  @override
  String get aiContextTaskNext => 'Next step';

  @override
  String get aiContextTaskBlockers => 'Blockers / errors';

  @override
  String get aiViewSummary => 'View summary';

  @override
  String get aiSummaryTitle => 'Session summary';

  @override
  String get aiSummaryEmpty => 'No summary content is available yet.';

  @override
  String get aiContextCompressed => 'Context compressed';

  @override
  String get aiContextAlreadyCompact => 'Context is already compact';

  @override
  String get aiRetryLastTurn => 'Retry last turn';

  @override
  String get aiRetryInitialization => 'Retry initialization';

  @override
  String get aiContinue => 'Continue';

  @override
  String get aiResumeToolPhase => 'Resume tool phase';

  @override
  String get aiRecoveryModeRetry => 'Retry last turn';

  @override
  String get aiRecoveryModeContinue => 'Continue generation';

  @override
  String get aiRecoveryModeTool => 'Resume tool phase';

  @override
  String get aiUnavailableToSend => 'Unavailable';

  @override
  String get aiReverseTabChat => 'Chat';

  @override
  String get aiReverseTabAnalysis => 'Analysis';

  @override
  String get aiReverseOpenAnalysis => 'APK Files';

  @override
  String get aiReverseBackToChat => 'Back to chat';

  @override
  String get aiAssistantTitle => 'I am your AI Reverse Assistant';

  @override
  String get aiAssistantSubtitle =>
      'You can ask about manifest analysis, hardening detection, etc.';

  @override
  String get aiMessageSendFailed =>
      'Message failed to send. Please check your network or configuration.';

  @override
  String get aiCodeCopied => 'Code copied to clipboard';

  @override
  String get aiOneClickCopy => 'Copy Code';

  @override
  String get aiBubbleActionsTitle => 'Bubble Actions';

  @override
  String get aiBubbleCopyCurrent => 'Copy current content';

  @override
  String get aiBubbleSelectText => 'Select text';

  @override
  String get aiBubbleUserTextTitle => 'User Message';

  @override
  String get aiBubbleAssistantTextTitle => 'AI Reply';

  @override
  String get aiBubbleThinkingTitle => 'Thinking';

  @override
  String get aiBubbleAnswerTitle => 'Answer';

  @override
  String get aiTestConnecting => 'Testing connection...';

  @override
  String aiTestSuccess(Object result) {
    return 'Test successful! Received reply: \n$result';
  }

  @override
  String aiTestFailed(Object error) {
    return 'Test failed: $error';
  }

  @override
  String get aiSavingAndTesting => 'Saving and testing connectivity...';

  @override
  String aiSaveFailed(Object error) {
    return 'Save failed (Connection test failed): \n$error';
  }

  @override
  String aiShowMoreMessages(Object count) {
    return 'Show earlier messages ($count)';
  }

  @override
  String get aiSearchInConversation => 'Search in conversation';

  @override
  String get aiSearchMessagesHint => 'Search message content...';

  @override
  String get aiSearchNoResults => 'No matching messages';

  @override
  String aiSearchResultCount(int count) {
    return '$count matches';
  }

  @override
  String get aiSearchRoleUser => 'Me';

  @override
  String get aiSearchRoleAssistant => 'AI';

  @override
  String get aiSearchRoleSystem => 'System';

  @override
  String get aiSearchRoleTool => 'Tool';

  @override
  String get aiSearchMessageNotFound =>
      'This message is not in the loaded conversation';

  @override
  String aiToolUnknown(String toolName) {
    return 'Unknown tool: $toolName';
  }

  @override
  String get aiToolCallFailed =>
      'Tool call failed. Please send keyword \'continue\' to retry';

  @override
  String get aiToolCalling => 'Calling tool...';

  @override
  String aiToolReading(String toolName) {
    return 'Reading $toolName...';
  }

  @override
  String get aiToolNameManifest => 'Manifest';

  @override
  String get aiToolNameDecompile => 'Decompile';

  @override
  String get aiToolNameSmali => 'Smali';

  @override
  String get aiToolNameSearch => 'Search';

  @override
  String get aiToolNamePackages => 'Packages';

  @override
  String get aiToolNameClasses => 'Classes';

  @override
  String get aiContinueKeyword => 'continue';

  @override
  String get projectCreate => 'Create';

  @override
  String projectCreated(Object name) {
    return 'Project created: $name';
  }

  @override
  String get projectName => 'Project Name';

  @override
  String get projectNameHint => 'Please enter project name';

  @override
  String get projectType => 'Project Type';

  @override
  String get newProject => 'Create Project';

  @override
  String get visualType => 'Visual';

  @override
  String get traditionalType => 'Traditional';

  @override
  String get xposedScripts => 'Xposed Scripts';

  @override
  String get projectNameEmpty => 'Project name cannot be empty';

  @override
  String get formatCode => 'Format Code';

  @override
  String get find => 'Find';

  @override
  String get replace => 'Replace';

  @override
  String get replaceWith => 'Replace with...';

  @override
  String get matchCase => 'Match Case';

  @override
  String get regex => 'Regex';

  @override
  String get prevMatch => 'Previous';

  @override
  String get nextMatch => 'Next';

  @override
  String get close => 'Close';

  @override
  String get replaceAll => 'Replace All';

  @override
  String get searchCode => 'Search code...';

  @override
  String get toggleReplace => 'Toggle Replace';

  @override
  String get aiConfigList => 'Config List';

  @override
  String get aiConfigNew => 'New';

  @override
  String get aiConfigCurrent => 'Current';

  @override
  String get aiConfigEmpty => 'No config yet, fill in the form below to save';

  @override
  String get aiConfigEditTitle => 'Edit Config';

  @override
  String get aiConfigNewTitle => 'New Config';

  @override
  String get aiConfigName => 'Config Name';

  @override
  String get aiConfigNameHint => 'e.g. OpenAI GPT-4';

  @override
  String get aiConfigSwitch => 'Switch to this config';

  @override
  String get aiConfigDelete => 'Delete config';

  @override
  String aiConfigDeleteConfirm(String name) {
    return 'Delete config \'$name\'?';
  }

  @override
  String get aiApiType => 'API Type';

  @override
  String get aiApiTypeOpenAI => 'OpenAI Compatible';

  @override
  String get aiApiTypeOpenAIResponses => 'OpenAI Responses';

  @override
  String get aiApiTypeAnthropic => 'Anthropic Claude';

  @override
  String get aiTutorial => 'Tutorial';

  @override
  String get aiBuiltinConfigName => 'Muxue API';

  @override
  String get aiBuiltinUseConfig => 'Use Muxue Endpoint';

  @override
  String get aiBuiltinSwitching => 'Switching to the built-in Muxue endpoint';

  @override
  String get aiBuyCardSecret => 'Buy Access Code';

  @override
  String get aiApiKeyConfigured => 'API Key configured';

  @override
  String get aiApiKeyNotConfigured => 'API Key not configured';

  @override
  String aiCurrentStatus(String status) {
    return 'Status: $status';
  }

  @override
  String aiCurrentInterface(String name) {
    return 'Current endpoint: $name';
  }

  @override
  String get terminal => 'Terminal';

  @override
  String get terminalFilterHint => 'Secondary Filter...';

  @override
  String get autoScroll => 'Auto Scroll';

  @override
  String get clearPanel => 'Clear view';

  @override
  String get consoleClearViewTooltip =>
      'Clears the current view only; persisted logs are kept';

  @override
  String get noLogs => 'No output yet';

  @override
  String get noLogsFiltered => 'No matching logs';

  @override
  String get logcatFullscreen => 'Fullscreen';

  @override
  String get consoleSourceSession => 'Session';

  @override
  String get consoleSourceFrida => 'Frida';

  @override
  String get consoleSourceXposed => 'Xposed';

  @override
  String get consoleSourceApp => 'App';

  @override
  String get consoleSourceCore => 'Core';

  @override
  String get consoleSourceSystem => 'System';

  @override
  String get consoleLevelDebug => 'Debug';

  @override
  String get consoleLevelInfo => 'Info';

  @override
  String get consoleLevelWarn => 'Warn';

  @override
  String get consoleLevelError => 'Error';

  @override
  String get consoleAll => 'All';

  @override
  String get consoleHistory => 'Persisted script logs';

  @override
  String get consolePauseOutput => 'Pause output';

  @override
  String get consoleResumeOutput => 'Resume output';

  @override
  String get consoleActions => 'Console actions';

  @override
  String get consoleCopyVisible => 'Copy visible logs';

  @override
  String get consoleExportVisible => 'Export visible logs';

  @override
  String consoleCopied(Object count) {
    return '$count logs copied';
  }

  @override
  String consoleCopiedTruncated(Object count, Object total) {
    return 'Too many logs; copied the latest $count of $total. Use export for the full set.';
  }

  @override
  String get consoleRegexSearch => 'Regex search';

  @override
  String get consoleCaseSensitive => 'Case sensitive';

  @override
  String get consoleExpandStack => 'Expand stack';

  @override
  String get consoleCollapseStack => 'Collapse stack';

  @override
  String get consoleExportDialogTitle => 'Export console logs';

  @override
  String get consoleNoHistory => 'No persisted script logs';

  @override
  String get consoleLiveBelow => 'Live output below';

  @override
  String get consoleLoadOlder => 'Load older logs';

  @override
  String get consoleLogCopied => 'Log copied';

  @override
  String get consoleDeleteHistory => 'Delete this conversation\'s logs';

  @override
  String get consoleDeleteHistoryConfirmTitle => 'Delete history logs?';

  @override
  String get consoleDeleteHistoryConfirmMessage =>
      'Persisted script logs for this conversation will be permanently deleted. This cannot be undone.';

  @override
  String get consoleDeleteHistoryDone =>
      'History logs deleted for this conversation';

  @override
  String get consoleDeleteHistoryUnavailable =>
      'No persisted records are linked to this session';

  @override
  String get apiManual => 'Manual';

  @override
  String get aiApiManualTitle => 'API AI Assistant';

  @override
  String get aiApiManualSubtitle => 'Ask me about JsxposedX API usage';

  @override
  String get visualEditorTab => 'Visual';

  @override
  String get codeEditorTab => 'Code';

  @override
  String get addBlock => 'Add Block';

  @override
  String get noBlocks => 'No hook blocks yet';

  @override
  String get noBlocksHint => 'Tap the button below to add your first block';

  @override
  String get blockHookMethod => 'Hook Method';

  @override
  String get blockHookMethodDesc =>
      'Hook a method with before/after/replace callback';

  @override
  String get blockHookConstructor => 'Hook Constructor';

  @override
  String get blockHookConstructorDesc => 'Hook a class constructor';

  @override
  String get blockReturnConst => 'Return Constant';

  @override
  String get blockReturnConstDesc =>
      'Force a method to return a constant value';

  @override
  String get blockLogParams => 'Log Params';

  @override
  String get blockLogParamsDesc =>
      'Log all parameters and return value of a method';

  @override
  String get blockSetField => 'Set Field';

  @override
  String get blockSetFieldDesc => 'Modify a field value (static or instance)';

  @override
  String get blockCustomCode => 'Custom Code';

  @override
  String get blockCustomCodeDesc => 'Write free-form JavaScript code';

  @override
  String get blockClassName => 'Class Name';

  @override
  String get blockClassNameHint => 'e.g. com.example.MyClass';

  @override
  String get blockMethodName => 'Method Name';

  @override
  String get blockMethodNameHint => 'e.g. login';

  @override
  String get blockParamTypes => 'Parameter Types';

  @override
  String get blockParamTypesHint =>
      'comma-separated, e.g. int, java.lang.String, boolean';

  @override
  String get blockTiming => 'Timing';

  @override
  String get blockTimingBefore => 'Before';

  @override
  String get blockTimingAfter => 'After';

  @override
  String get blockTimingReplace => 'Replace';

  @override
  String get blockConstValue => 'Return Value';

  @override
  String get blockConstValueHint => 'e.g. true';

  @override
  String get blockConstType => 'Value Type';

  @override
  String get blockFieldName => 'Field Name';

  @override
  String get blockFieldNameHint => 'e.g. isVip';

  @override
  String get blockFieldValue => 'Field Value';

  @override
  String get blockFieldValueHint => 'e.g. true';

  @override
  String get blockIsStaticField => 'Static Field';

  @override
  String get blockCustomJs => 'JavaScript Code';

  @override
  String get blockCustomJsHint => 'Jx.log(\"hello\");';

  @override
  String get blockSelectType => 'Select Block Type';

  @override
  String get blockHookBefore => 'Hook Before';

  @override
  String get blockHookAfter => 'Hook After';

  @override
  String get blockHookReplace => 'Hook Replace';

  @override
  String get blockBeforeConstructor => 'Before Constructor';

  @override
  String get blockAfterConstructor => 'After Constructor';

  @override
  String get blockLog => 'Log';

  @override
  String get blockLogException => 'Log Exception';

  @override
  String get blockConsoleLog => 'Console Log';

  @override
  String get blockStackTrace => 'Stack Trace';

  @override
  String get blockGetField => 'Get Field';

  @override
  String get blockGetInt => 'Get Int';

  @override
  String get blockSetInt => 'Set Int';

  @override
  String get blockGetBool => 'Get Bool';

  @override
  String get blockSetBool => 'Set Bool';

  @override
  String get blockGetArg => 'Get Arg';

  @override
  String get blockSetArg => 'Set Arg';

  @override
  String get blockGetResult => 'Get Result';

  @override
  String get blockSetResult => 'Set Result';

  @override
  String get blockCallMethod => 'Call Method';

  @override
  String get blockCallStatic => 'Call Static';

  @override
  String get blockNewInstance => 'New Instance';

  @override
  String get blockIf => 'If / Else';

  @override
  String get blockForLoop => 'For Loop';

  @override
  String get blockVarAssign => 'Variable';

  @override
  String get blockToast => 'Toast';

  @override
  String get blockGetApplication => 'Get Application';

  @override
  String get blockGetPackageName => 'Get Package Name';

  @override
  String get blockGetSharedPrefs => 'Get SharedPrefs';

  @override
  String get blockGetPrefString => 'Get Pref String';

  @override
  String get blockGetBuild => 'Get Build Info';

  @override
  String get blockStartActivity => 'Start Activity';

  @override
  String get blockFindClass => 'Find Class';

  @override
  String get blockMessage => 'Message';

  @override
  String get blockMessageHint => 'Log content';

  @override
  String get blockTag => 'Tag';

  @override
  String get blockTagHint => 'e.g. Net.request';

  @override
  String get blockValue => 'Value';

  @override
  String get blockValueHint => 'e.g. true';

  @override
  String get blockIndex => 'Index';

  @override
  String get blockIndexHint => 'e.g. 0';

  @override
  String get blockVarName => 'Var Name';

  @override
  String get blockVarNameHint => 'e.g. result';

  @override
  String get blockArgs => 'Args';

  @override
  String get blockArgsHint => 'comma-separated, e.g. arg0, \"hello\", 123';

  @override
  String get blockCondition => 'Condition';

  @override
  String get blockConditionHint => 'e.g. x > 0';

  @override
  String get blockFrom => 'From';

  @override
  String get blockFromHint => 'e.g. 0';

  @override
  String get blockTo => 'To';

  @override
  String get blockToHint => 'e.g. 10';

  @override
  String get blockConstTypeHint => 'Select type';

  @override
  String get blockPrefsName => 'Prefs Name';

  @override
  String get blockPrefsNameHint => 'e.g. app_config';

  @override
  String get blockPrefKey => 'Key';

  @override
  String get blockPrefKeyHint => 'e.g. token';

  @override
  String get blockSlotBody => 'Body';

  @override
  String get blockSlotBefore => 'Before';

  @override
  String get blockSlotAfter => 'After';

  @override
  String get blockSlotThen => 'Then';

  @override
  String get blockSlotElse => 'Else';

  @override
  String get blockConsoleWarn => 'Console Warn';

  @override
  String get blockConsoleError => 'Console Error';

  @override
  String get blockGetClassName => 'Get Class Name';

  @override
  String get blockCallMethodTyped => 'Call Method (Typed)';

  @override
  String get blockCallStaticAuto => 'Call Static (Auto)';

  @override
  String get blockNewInstanceTyped => 'New Instance (Typed)';

  @override
  String get blockGetPrefInt => 'Get Pref Int';

  @override
  String get blockGetPrefBool => 'Get Pref Bool';

  @override
  String get blockGetSystemProp => 'Get System Property';

  @override
  String get blockLoadClass => 'Load Class';

  @override
  String get blockHookAllMethods => 'Hook All Overloads';

  @override
  String get blockHookAllConstructors => 'Hook All Constructors';

  @override
  String get blockUnhook => 'Remove Hook';

  @override
  String get blockGetLong => 'Get Long';

  @override
  String get blockSetLong => 'Set Long';

  @override
  String get blockGetFloat => 'Get Float';

  @override
  String get blockSetFloat => 'Set Float';

  @override
  String get blockGetDouble => 'Get Double';

  @override
  String get blockSetDouble => 'Set Double';

  @override
  String get blockGetThrowable => 'Get Throwable';

  @override
  String get blockSetThrowable => 'Set Throwable';

  @override
  String get blockGetMethods => 'Get Methods';

  @override
  String get blockGetFields => 'Get Fields';

  @override
  String get blockInstanceOf => 'Instance Of';

  @override
  String get blockSetExtra => 'Set Extra Data';

  @override
  String get blockGetExtra => 'Get Extra Data';

  @override
  String get pickVariable => 'Pick Variable';

  @override
  String get contextVariables => 'Context Variables';

  @override
  String get userVariables => 'User Variables';

  @override
  String get noVariablesAvailable => 'No variables available';

  @override
  String get collapseAll => 'Collapse All';

  @override
  String get expandAll => 'Expand All';

  @override
  String get importScript => 'Import';

  @override
  String get selectScriptType => 'Select Script Type';

  @override
  String get traditionalScriptDesc => 'Traditional Hook Script';

  @override
  String get visualScriptDesc => 'Visual Script';

  @override
  String get saveScript => 'Save';

  @override
  String get exportScript => 'Export';

  @override
  String get scriptSaved => 'Script saved';

  @override
  String get scriptExported => 'Script exported';

  @override
  String get reservedScriptFileName =>
      'Reserved internal file name. Please use a different file name';

  @override
  String aiScriptSavedTo(String target, String name) {
    return 'Saved to $target: $name';
  }

  @override
  String get runScript => 'Run';

  @override
  String aiScriptRunning(String target, String name) {
    return '$target script enabled: $name';
  }

  @override
  String get exportConversation => 'Export';

  @override
  String get exportingConversation => 'Exporting conversation...';

  @override
  String conversationExported(String path) {
    return 'Conversation exported to $path';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportFormat => 'Export Format';

  @override
  String get exportOptions => 'Export Options';

  @override
  String get includeToolCalls => 'Include Tool Calls';

  @override
  String get includeToolCallsDesc =>
      'Export AI tool invocations and parameters';

  @override
  String get includeThinking => 'Include Thinking Process';

  @override
  String get includeThinkingDesc => 'Export AI reasoning and thought content';

  @override
  String get preview => 'Preview';

  @override
  String get previewTruncated => 'Preview content truncated';

  @override
  String get copyToClipboard => 'Copy';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get share => 'Share';

  @override
  String get conversationExport => 'Conversation Export';

  @override
  String get exportToFile => 'Save File';

  @override
  String aiScriptSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get manifestBasicInfo => 'Basic Info';

  @override
  String get manifestPackage => 'Package';

  @override
  String get manifestMinSdk => 'Min SDK';

  @override
  String get manifestTargetSdk => 'Target SDK';

  @override
  String get manifestDebuggable => 'Debuggable';

  @override
  String get manifestAllowBackup => 'Allow Backup';

  @override
  String manifestPermissions(int count) {
    return 'Permissions ($count)';
  }

  @override
  String get manifestNoPermissions => 'No permissions';

  @override
  String get manifestActivities => 'Activities';

  @override
  String get manifestServices => 'Services';

  @override
  String get manifestReceivers => 'Receivers';

  @override
  String get manifestProviders => 'Providers';

  @override
  String manifestNoItems(String name) {
    return 'No $name';
  }

  @override
  String get manifestExported => 'exported';

  @override
  String get apkNoAiSession => 'No AI session linked';

  @override
  String get apkAiAnalyze => 'AI Analyze';

  @override
  String apkSentToAi(String name) {
    return 'Sent to AI: analyzing $name';
  }

  @override
  String apkAnalyzeSmaliPrompt(String className) {
    return 'Please analyze the Smali code of $className, explain the logic and suggest possible Hook points.';
  }

  @override
  String apkAnalyzeJavaPrompt(String className) {
    return 'Please analyze the decompiled Java code of $className, explain the logic and suggest possible Hook points.';
  }

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get sendToAi => 'Send to AI';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String apkAnalyzeSelectedCode(
    String className,
    String language,
    String code,
  ) {
    return 'The following is a $language code snippet from $className, please help me analyze it:\n\n$code';
  }

  @override
  String get dexSearchHint => 'Search class name...';

  @override
  String dexNoClassFound(String keyword) {
    return 'No class found containing \"$keyword\"';
  }

  @override
  String dexCopied(String name) {
    return 'Copied: $name';
  }

  @override
  String get dexCopyShortName => 'Copy Class Name';

  @override
  String get dexCopyFullName => 'Copy Fully Qualified Name';

  @override
  String get soAskAi => 'Ask AI';

  @override
  String soSentToAi(String name) {
    return 'Sent to AI: analyzing $name';
  }

  @override
  String get lsposedNotAvailable =>
      'LSPosed service unavailable. Make sure the module is activated in LSPosed and restart the app.';

  @override
  String lsposedAddingScope(String name) {
    return 'Requesting to add $name to scope...';
  }

  @override
  String lsposedScopeRequestedCheckNotification(String name) {
    return 'Scope request sent for $name. Check your notification bar to approve.';
  }

  @override
  String lsposedAddFailed(String name) {
    return 'Failed to add $name';
  }

  @override
  String get lsposedAddFailedService =>
      'Add failed: LSPosed service unavailable';

  @override
  String get aiMethodDetail => 'Method Details';

  @override
  String get aiMethodName => 'Method Name';

  @override
  String get aiMethodModifier => 'Modifier';

  @override
  String get aiMethodReturnType => 'Return Type';

  @override
  String get aiMethodParams => 'Parameters';

  @override
  String get aiMethodClass => 'Class';

  @override
  String get aiMethodHookHint => 'Hook Hint';

  @override
  String get aiMethodCopyFull => 'Copy Full Path';

  @override
  String get overlayMemoryToolTitle => 'Memory Tool';

  @override
  String get overlayFloatingToolWindow => 'Floating tool window';

  @override
  String get overlayWindowNotificationContent => 'Overlay is running';

  @override
  String get overlayWindowFallbackTitle => 'Overlay Window';

  @override
  String get overlayWindowUnknownSceneTitle => 'Overlay scene unavailable';

  @override
  String get overlayWindowUnknownSceneDescription =>
      'The requested overlay scene is not registered, so rendering was stopped.';

  @override
  String get overlayQuickWorkspace => 'Quick Workspace';

  @override
  String get overlayQuickWorkspaceDescription =>
      'Tap the floating bubble to open this panel. Use the top-right buttons to minimize or close it.';

  @override
  String get overlayBubbleFeatureTitle => 'Floating Bubble';

  @override
  String get overlayBubbleFeatureDescription => 'Single tap opens the panel.';

  @override
  String get overlayPanelFeatureTitle => 'Stable Panel';

  @override
  String get overlayPanelFeatureDescription =>
      'Uses plain Material rendering to reduce visual artifacts.';

  @override
  String get overlayConnected => 'Overlay connected';

  @override
  String get memoryToolTabSearch => 'Search';

  @override
  String get memoryToolTabBrowse => 'Browse';

  @override
  String get memoryToolTabPointer => 'Pointer';

  @override
  String get memoryToolTabEdit => 'Edit';

  @override
  String get memoryToolTabSaved => 'Saved';

  @override
  String get memoryToolTabWatch => 'Watch';

  @override
  String get memoryToolSearchTabTitle => 'Search Parameters';

  @override
  String get memoryToolSearchTabSubtitle =>
      'Use this area for first scan, narrowing, and read entry points.';

  @override
  String get memoryToolSearchModeLabel => 'Mode';

  @override
  String get memoryToolActionPanelTitle => 'Action Panel';

  @override
  String get memoryToolActionPanelSubtitle =>
      'Reserved for first scan, next scan, and read operations.';

  @override
  String get memoryToolFieldValue => 'Value';

  @override
  String get memoryToolFieldValuePlaceholder => '100.0';

  @override
  String get memoryToolFieldValueHint => 'Enter the value to search';

  @override
  String get memoryToolFieldType => 'Type';

  @override
  String get memoryToolFieldTypePlaceholder => 'Int32';

  @override
  String get memoryToolFieldScope => 'Scope';

  @override
  String get memoryToolFieldScopePlaceholder => 'All memory';

  @override
  String get memoryToolFieldSearchMode => 'Search Mode';

  @override
  String get memoryToolFieldFuzzyMode => 'Fuzzy Filter';

  @override
  String get memoryToolFieldValueCategory => 'Search Type';

  @override
  String get memoryToolFieldValueTypeOption => 'Search Format';

  @override
  String get memoryToolFieldRangeSection => 'Custom Sections';

  @override
  String get memoryToolTextEncodingLabel => 'Text Encoding';

  @override
  String get memoryToolTextEncodingUtf8 => 'UTF-8';

  @override
  String get memoryToolTextEncodingUtf16Le => 'UTF-16LE';

  @override
  String get memoryToolSearchExact => 'Exact Scan';

  @override
  String get memoryToolSearchFuzzy => 'Fuzzy Scan';

  @override
  String get memoryToolSearchFuzzyUnknown => 'Unknown Initial';

  @override
  String get memoryToolSearchFuzzyUnchanged => 'Unchanged';

  @override
  String get memoryToolSearchFuzzyChanged => 'Changed';

  @override
  String get memoryToolSearchFuzzyIncreased => 'Increased';

  @override
  String get memoryToolSearchFuzzyDecreased => 'Decreased';

  @override
  String get memoryToolSearchFuzzyHint =>
      'Fuzzy first scan can start without a value. Enter the current value when filtering next.';

  @override
  String get memoryToolSearchFuzzyUnsupportedHint =>
      'Fuzzy scan currently supports fixed-width numeric types only.';

  @override
  String get memoryToolSearchBytesHint => 'Example: 12 34 AB CD';

  @override
  String get memoryToolSearchTextHint => 'Enter the text to search';

  @override
  String get memoryToolSearchTypePendingHint =>
      'This search type is not wired to the scan core yet.';

  @override
  String get memoryToolRangePresetPendingHint =>
      'Current scans still use all readable memory. Range presets are UI-only for now.';

  @override
  String get memoryToolEndianLabel => 'Little Endian';

  @override
  String get memoryToolValueCategoryInteger => 'Integer';

  @override
  String get memoryToolValueCategoryDecimal => 'Decimal';

  @override
  String get memoryToolValueCategoryBytes => 'Bytes';

  @override
  String get memoryToolValueCategoryText => 'Text';

  @override
  String get memoryToolValueCategoryGroup => 'Group';

  @override
  String get memoryToolValueCategoryAdvanced => 'Advanced';

  @override
  String get memoryToolValueTypeI8 => 'I8';

  @override
  String get memoryToolValueTypeI16 => 'I16';

  @override
  String get memoryToolValueTypeI32 => 'I32';

  @override
  String get memoryToolValueTypeI64 => 'I64';

  @override
  String get memoryToolValueTypeF32 => 'F32';

  @override
  String get memoryToolValueTypeF64 => 'F64';

  @override
  String get memoryToolValueTypeBytes => 'AOB';

  @override
  String get memoryToolValueTypeXor => 'XOR';

  @override
  String get memoryToolValueTypeAuto => 'AUTO';

  @override
  String get memoryToolValueTypeText => 'TEXT';

  @override
  String get memoryToolValueTypeGroup => 'GROUP';

  @override
  String get memoryToolRangePresetCommon => 'Common';

  @override
  String get memoryToolRangePresetJava => 'Java';

  @override
  String get memoryToolRangePresetNative => 'Native';

  @override
  String get memoryToolRangePresetCode => 'Code';

  @override
  String get memoryToolRangePresetAll => 'All';

  @override
  String get memoryToolRangePresetCustom => 'Custom';

  @override
  String get memoryToolRangeSectionAnonymous => 'Anonymous';

  @override
  String get memoryToolRangeSectionJava => 'Java';

  @override
  String get memoryToolRangeSectionJavaHeap => 'Java Heap';

  @override
  String get memoryToolRangeSectionCAlloc => 'C Alloc';

  @override
  String get memoryToolRangeSectionCHeap => 'C Heap';

  @override
  String get memoryToolRangeSectionCData => 'C Data';

  @override
  String get memoryToolRangeSectionCBss => 'C Bss';

  @override
  String get memoryToolRangeSectionCodeApp => 'App Code';

  @override
  String get memoryToolRangeSectionCodeSys => 'System Code';

  @override
  String get memoryToolRangeSectionStack => 'Stack';

  @override
  String get memoryToolRangeSectionAshmem => 'Ashmem';

  @override
  String get memoryToolRangeSectionOther => 'Other';

  @override
  String get memoryToolRangeSectionBad => 'Bad';

  @override
  String get memoryToolActionFirstScan => 'First Scan';

  @override
  String get memoryToolActionNextScan => 'Next Scan';

  @override
  String get memoryToolActionRead => 'Read';

  @override
  String get memoryToolActionReset => 'Reset Session';

  @override
  String get memoryToolEditTabTitle => 'Edit Workspace';

  @override
  String get memoryToolEditTabSubtitle =>
      'A good place for address writes, batch edits, and freeze entry points.';

  @override
  String get memoryToolEditActionWriteValue =>
      'Write a new value to the target address';

  @override
  String get memoryToolEditActionFreezeValue =>
      'Add the result to the freeze list and keep it stable';

  @override
  String get memoryToolEditActionBatchWrite =>
      'Apply a batch write to filtered results';

  @override
  String get memoryToolPatchTabTitle => 'Patches & Scripts';

  @override
  String get memoryToolPatchTabSubtitle =>
      'Suitable for hex patches, asm edits, and restore actions.';

  @override
  String get memoryToolPatchActionHex => 'Hex patch entry';

  @override
  String get memoryToolPatchActionAsm => 'Assembly edit entry';

  @override
  String get memoryToolPatchActionRestore =>
      'Restore original values and patches';

  @override
  String get memoryToolWatchTabTitle => 'Watch List';

  @override
  String get memoryToolWatchTabSubtitle =>
      'Use this tab for persistent watch values and freeze states.';

  @override
  String get memoryToolSessionTitle => 'Search Session';

  @override
  String get memoryToolSessionEmpty =>
      'No active session yet. Start with a first scan.';

  @override
  String get memoryToolSessionMismatch =>
      'The current session belongs to another process. Run first scan again.';

  @override
  String get memoryToolSessionPid => 'Session PID';

  @override
  String get memoryToolSessionRegionCount => 'Regions';

  @override
  String get memoryToolSessionResultCount => 'Results';

  @override
  String get memoryToolSessionSelectedCount => 'Selected';

  @override
  String get memoryToolSessionPageCount => 'Pages';

  @override
  String get memoryToolSessionRenderedCount => 'Rendered';

  @override
  String get memoryToolSessionBoundToCurrent => 'Bound to current process';

  @override
  String get memoryToolTaskFirstScanTitle => 'First Scan In Progress';

  @override
  String get memoryToolTaskNextScanTitle => 'Next Scan In Progress';

  @override
  String get memoryToolTaskRunningHint =>
      'Reading the target process memory. You can cancel the scan at any time.';

  @override
  String get memoryToolTaskElapsedLabel => 'Elapsed';

  @override
  String get memoryToolTaskRegionsLabel => 'Regions';

  @override
  String get memoryToolTaskEntriesLabel => 'Candidates';

  @override
  String get memoryToolTaskBytesLabel => 'Bytes';

  @override
  String get memoryToolTaskResultCountLabel => 'Results';

  @override
  String get memoryToolTaskCancelAction => 'Cancel Scan';

  @override
  String get memoryToolTaskCancelled => 'Scan cancelled.';

  @override
  String get memoryToolTaskFailedFallback => 'Scan failed. Please try again.';

  @override
  String get memoryToolResultTitle => 'Matched Results';

  @override
  String get memoryToolResultEmpty => 'There are no matched results yet.';

  @override
  String get memoryToolResultInactiveHint =>
      'Run a first scan and matched addresses will appear here.';

  @override
  String get memoryToolResultAddress => 'Address';

  @override
  String get memoryToolResultRegion => 'Region';

  @override
  String get memoryToolResultType => 'Type';

  @override
  String get memoryToolResultValue => 'Value';

  @override
  String get memoryToolResultPreviousValue => 'Previous';

  @override
  String get memoryToolFrozenBadge => 'Frozen';

  @override
  String get memoryToolResultDetailTitle => 'Result Details';

  @override
  String get memoryToolResultDetailActionsLabel => 'Quick Actions';

  @override
  String get memoryToolResultDetailActionEdit => 'Edit';

  @override
  String get memoryToolResultDetailActionWatch => 'Add to Watch';

  @override
  String get memoryToolResultDetailActionCopyAddress => 'Copy Address';

  @override
  String get memoryToolResultDetailActionCopyValue => 'Copy Value';

  @override
  String get memoryToolResultActionPointerScan => 'Pointer Scan';

  @override
  String get memoryToolResultActionAutoChaseStatic => 'Auto Locate';

  @override
  String get memoryToolResultActionJumpToPointer => 'Jump to Pointer';

  @override
  String get memoryToolResultActionPreviewMemoryBlock => 'Preview Memory Block';

  @override
  String get memoryToolResultActionOffsetPreview => 'Calculate Offset';

  @override
  String get memoryToolJumpAddressTitle => 'Address Jump';

  @override
  String get memoryToolJumpAddressFieldLabel => 'Target Address';

  @override
  String get memoryToolJumpAddressAction => 'Jump to Target Address';

  @override
  String get memoryToolJumpAddressInvalid => 'Invalid address';

  @override
  String get memoryToolResultActionCopyHex => 'Copy Hexadecimal';

  @override
  String get memoryToolResultActionCopyReverseHex => 'Copy Reverse Hexadecimal';

  @override
  String get memoryToolPointerScanTitle => 'Pointer Scan';

  @override
  String get memoryToolPointerAutoChaseTitle => 'Auto Locate';

  @override
  String get memoryToolPointerTargetAddressLabel => 'Target Address';

  @override
  String get memoryToolPointerWidthLabel => 'Pointer Width';

  @override
  String get memoryToolPointerMaxOffsetLabel => 'Max Offset';

  @override
  String get memoryToolPointerMaxDepthLabel => 'Pointer Depth';

  @override
  String get memoryToolPointerAlignmentLabel => 'Alignment';

  @override
  String get memoryToolPointerAlignmentPointerWidth => 'Use Pointer Width';

  @override
  String get memoryToolPointerInvalidMaxOffset => 'Enter a valid offset.';

  @override
  String get memoryToolPointerInvalidMaxDepth => 'Enter a depth from 1 to 12.';

  @override
  String get memoryToolPointerActionContinueSearch =>
      'Continue Searching Upper Pointer';

  @override
  String get memoryToolPointerActionJumpToTarget => 'Jump to Pointer Target';

  @override
  String get memoryToolPointerActionCopyPointerAddress =>
      'Copy Pointer Address';

  @override
  String get memoryToolPointerActionCopyPointedAddress =>
      'Copy Pointed Address';

  @override
  String get memoryToolPointerActionCopyTargetAddress => 'Copy Target Address';

  @override
  String get memoryToolPointerActionCopyExpression => 'Copy Expression';

  @override
  String get memoryToolPointerOffsetLabel => 'Offset';

  @override
  String get memoryToolPointerBaseAddressLabel => 'Base Address';

  @override
  String get memoryToolPointerPointerAddressLabel => 'Pointer Address';

  @override
  String get memoryToolPointerBadgeAuto => 'Recommended';

  @override
  String get memoryToolPointerBadgeStatic => 'Static';

  @override
  String get memoryToolPointerEmpty =>
      'Long press a search, browse, or saved result and choose Pointer Scan.';

  @override
  String memoryToolPointerLoadedCount(int loaded, int total) {
    return 'Loaded $loaded / Total $total';
  }

  @override
  String get memoryToolPointerTaskRunningTitle => 'Pointer Scan Running';

  @override
  String get memoryToolPointerStopReasonStaticReached =>
      'Static region reached';

  @override
  String get memoryToolPointerStopReasonNoMorePointers =>
      'No more upper pointers';

  @override
  String get memoryToolPointerStopReasonMaxDepth => 'Pointer depth reached';

  @override
  String get memoryToolPointerStopReasonCancelled => 'Cancelled';

  @override
  String get memoryToolPointerStopReasonFailed => 'Scan failed';

  @override
  String get memoryToolOffsetPreviewTitle => 'Offset Preview';

  @override
  String get memoryToolOffsetPreviewOffsetLabel => 'Offset';

  @override
  String get memoryToolOffsetPreviewHexLabel => 'HEX';

  @override
  String get memoryToolOffsetPreviewTargetAddress => 'Target Address';

  @override
  String get memoryToolOffsetPreviewTargetValue => 'Target Value';

  @override
  String get memoryToolOffsetPreviewInvalid => 'Enter a valid offset.';

  @override
  String get memoryToolOffsetPreviewUnreadable =>
      'Target address is unreadable.';

  @override
  String get memoryToolBrowseEmpty =>
      'Long press a search result and choose Preview Memory Block.';

  @override
  String get memoryToolResultActionTitle => 'More Actions';

  @override
  String get memoryToolResultActionSelectCurrent => 'Select Current';

  @override
  String get memoryToolResultActionSelectCurrentHint =>
      'Add the current result to the selection set for later unified actions.';

  @override
  String get memoryToolResultActionStartMultiSelect => 'Enter Multi-Select';

  @override
  String get memoryToolResultActionStartMultiSelectHint =>
      'Start multi-select and batch operations from the current result.';

  @override
  String get memoryToolResultActionBatchEdit => 'Batch Edit';

  @override
  String get memoryToolResultActionBatchEditHint =>
      'Reserve an entry point for future batch write and filtered edit flows.';

  @override
  String get memoryToolBatchEditIncrementUnsupported =>
      'Increment mode only supports numeric types.';

  @override
  String get memoryToolBatchEditNoReadableResults =>
      'No readable selected results.';

  @override
  String get memoryToolBatchEditIncrementLabel => 'Increment';

  @override
  String get memoryToolBatchEditStepLabel => 'Step';

  @override
  String get memoryToolBatchEditPreviewLabel => 'Preview';

  @override
  String get memoryToolResultActionSaveToSaved => 'Save to Saved';

  @override
  String get memoryToolResultActionSaveToSavedHint =>
      'Add the current result to the saved list for later edits and freeze actions.';

  @override
  String memoryToolSavedToSavedMessage(Object count) {
    return 'Added $count item(s) to Saved';
  }

  @override
  String get memoryToolDebugAccessRead => 'Read';

  @override
  String get memoryToolDebugAccessWrite => 'Write';

  @override
  String get memoryToolDebugAccessReadWrite => 'Read/Write';

  @override
  String get memoryToolDebugBreakpointsTitle => 'Breakpoints';

  @override
  String get memoryToolDebugBreakpointsTab => 'Breakpoints';

  @override
  String get memoryToolDebugWritersTitle => 'Writers';

  @override
  String get memoryToolDebugDetailTitle => 'Detail';

  @override
  String get memoryToolDebugEmptyBreakpoints => 'No breakpoints yet';

  @override
  String get memoryToolDebugEnabled => 'Enabled';

  @override
  String get memoryToolDebugDisabled => 'Disabled';

  @override
  String get memoryToolDebugPauseOnHit => 'Pause On Hit';

  @override
  String get memoryToolDebugRecordOnly => 'Record Only';

  @override
  String get memoryToolDebugHitCountUnit => 'hits';

  @override
  String get memoryToolDebugLastHitPrefix => 'Last hit';

  @override
  String get memoryToolDebugEmptyWriters =>
      'No writer groups for the selected breakpoint';

  @override
  String get memoryToolDebugThreadCountUnit => 'threads';

  @override
  String get memoryToolDebugEmptyDetail =>
      'Select a writer group to inspect details';

  @override
  String get memoryToolDebugCurrentValue => 'Current Value';

  @override
  String get memoryToolDebugNoHitYet => 'No hit yet';

  @override
  String get memoryToolDebugBreakpointAddress => 'Breakpoint Address';

  @override
  String get memoryToolDebugPointer => 'Pointer';

  @override
  String get memoryToolDebugAnonymousModule => '[anonymous]';

  @override
  String get memoryToolDebugModuleOffset => 'Module Offset';

  @override
  String get memoryToolDebugInstruction => 'Instruction';

  @override
  String get memoryToolDebugCommonRewrite => 'Common Rewrite';

  @override
  String get memoryToolDebugRecentHits => 'Recent Hits';

  @override
  String get memoryToolDebugStatBreakpoints => 'Breakpoints';

  @override
  String get memoryToolDebugStatActive => 'Active';

  @override
  String get memoryToolDebugStatWriters => 'Writers';

  @override
  String get memoryToolDebugStatCurrentHits => 'Hits';

  @override
  String get memoryToolDebugStatPending => 'Pending';

  @override
  String get memoryToolDebugStatLength => 'Length';

  @override
  String get memoryToolDebugSelectProcessFirst => 'Select a process first';

  @override
  String get memoryToolDebugSelectProcessHint =>
      'Create a watchpoint from a long-press result to inspect hit records here.';

  @override
  String get memoryToolDebugActionCopyValue => 'Copy Value';

  @override
  String get memoryToolDebugActionCopyHex => 'Copy Hex';

  @override
  String get memoryToolDebugActionCopyReverseHex => 'Copy Reverse Hex';

  @override
  String get memoryToolDebugActionBrowseAddress => 'Browse Address';

  @override
  String get memoryToolDebugActionPointerScan => 'Pointer Scan';

  @override
  String get memoryToolDebugActionAutoChase => 'Auto Chase';

  @override
  String get memoryToolDebugActionCopyAddress => 'Copy Address';

  @override
  String get memoryToolDebugActionBrowseHitPointer => 'Browse Hit Pointer';

  @override
  String get memoryToolDebugActionCopyModuleOffset => 'Copy Module Offset';

  @override
  String get memoryToolDebugActionCopyInstruction => 'Copy Instruction';

  @override
  String get memoryToolDebugActionCopyRewrite => 'Copy Rewrite';

  @override
  String get memoryToolResultActionAddWatch => 'Add to Watch List';

  @override
  String get memoryToolResultActionAddWatchHint =>
      'Add the current result to the watch area for continuous observation.';

  @override
  String get memoryToolResultActionFreeze => 'Add to Freeze Queue';

  @override
  String get memoryToolResultActionFreezeHint =>
      'Reserve an entry point for future freeze and keep-value-stable actions.';

  @override
  String get memoryToolSavedEmpty => 'No saved items';

  @override
  String get memoryToolResultCalculatorTitle => 'Offset / XOR';

  @override
  String memoryToolResultCalculatorSummary(
    Object selectedCount,
    Object pairCount,
  ) {
    return '$selectedCount selected, $pairCount pairs';
  }

  @override
  String get memoryToolResultCalculatorNeedAtLeastTwo =>
      'Select at least 2 integer results.';

  @override
  String get memoryToolResultCalculatorValues => 'Values';

  @override
  String get memoryToolResultCalculatorCombinations => 'Combinations';

  @override
  String get memoryToolResultCalculatorOffset => 'Offset';

  @override
  String get memoryToolResultCalculatorXor => 'XOR';

  @override
  String get memoryToolAssemblyPreviewTitle => 'Assembly Preview';

  @override
  String memoryToolAssemblyPreviewCount(int count) {
    return '$count addresses';
  }

  @override
  String get memoryToolAssemblyPreviewEmpty => 'No assembly can be rendered.';

  @override
  String get memoryToolResultSelectionDialogTitle => 'Result List Settings';

  @override
  String get memoryToolResultSelectionSearchDescription =>
      'Controls how many search results are rendered now and also caps multi-select, save, and batch actions.';

  @override
  String get memoryToolResultSelectionBrowseDescription =>
      'Controls browse-page selection capacity and page stats without clearing already loaded memory results.';

  @override
  String get memoryToolResultSelectionFieldLabel => 'Item limit';

  @override
  String get memoryToolResultSelectionHelperText =>
      'Recommended range: 50 - 200. Larger values make rendering and batch actions heavier.';

  @override
  String get memoryToolResultSelectionPresetLabel => 'Quick presets';

  @override
  String get memoryToolResultSelectionUnit => 'items';

  @override
  String get memoryToolResultSelectionRequired =>
      'Enter an integer greater than 0.';

  @override
  String get memoryToolResultSelectionInvalid =>
      'Enter an integer greater than 0.';

  @override
  String memoryToolResultSelectionCurrent(int count) {
    return 'Current value: $count items';
  }

  @override
  String get memoryToolTargetProcess => 'Target Process';

  @override
  String get memoryToolValidationValueRequired => 'Enter a search value first.';

  @override
  String get memoryToolValidationBytesInvalid =>
      'Invalid byte pattern. Use even-length hex such as 12 34 AB.';

  @override
  String get memoryToolValidationIntegerInvalid =>
      'Integer types only accept whole numbers.';

  @override
  String get memoryToolValidationIntegerOutOfRange =>
      'The integer value is outside the supported range for this type.';

  @override
  String get memoryToolValidationDecimalInvalid =>
      'Enter a valid decimal number for this type.';

  @override
  String get memoryToolValidationGroupInvalid =>
      'Invalid group search format. Example: i32:100;i32:200::32';

  @override
  String get memoryToolValidationGroupMissingWindow =>
      'Group search is missing ::window. Example: i32:100;i32:200::32';

  @override
  String get memoryToolValidationGroupInvalidWindow =>
      'Group search window must be an integer greater than 0.';

  @override
  String get memoryToolValidationGroupWindowTooLarge =>
      'Group search window supports at most 4096 bytes.';

  @override
  String get memoryToolValidationGroupTooFewConditions =>
      'Group search requires at least two conditions.';

  @override
  String get memoryToolValidationTypeUnsupported =>
      'This search type is not wired to the scan core yet.';

  @override
  String get memoryToolProcessTerminatedTitle => 'Target Process Closed';

  @override
  String get memoryToolProcessTerminatedDescription =>
      'The selected target process has exited. The current search session and selections were cleared. Please pick a process again before continuing.';

  @override
  String get memoryToolProcessTerminatedAction => 'OK';

  @override
  String get create => 'Create';

  @override
  String get createScript => 'Create Script';

  @override
  String get scriptName => 'Script Name';

  @override
  String get newScript => 'New Script';

  @override
  String get createSuccess => 'Created successfully';

  @override
  String get createFailed => 'Creation failed';

  @override
  String get importSuccess => 'Imported successfully';

  @override
  String get importFailed => 'Import failed';

  @override
  String get shareSuccess => 'Shared successfully';

  @override
  String get shareFailed => 'Share failed';

  @override
  String get deleteScriptHint => 'Confirm deletion of this script?';

  @override
  String get deleteSuccess => 'Deleted successfully';

  @override
  String get deleteFailed => 'Deletion failed';

  @override
  String get aiBuiltinLoginTitle => 'Sign in to Muxue';

  @override
  String get aiBuiltinLoginDesktopUnsupported =>
      'The in-app browser is available on Android only. Sign in with a system browser, then enter the API key here.';

  @override
  String get aiBuiltinOpenSite => 'Open sign-in page';

  @override
  String get aiBuiltinLoginGuideTitle => 'Register or sign in here';

  @override
  String get aiBuiltinLoginGuideBody =>
      'Email must be QQ / Gmail / 163. Make sure the account has credit. Existing accounts can sign in directly.';

  @override
  String get aiBuiltinLoginDetected => 'Signed in, loading groups';

  @override
  String get aiBuiltinCreating => 'Creating key';

  @override
  String get aiBuiltinLoginDoneTitle => 'Key saved to the built-in config';

  @override
  String get aiBuiltinLoginFailedTitle => 'Action not completed';

  @override
  String get aiBuiltinLoginLoadFailed => 'Page failed to load';

  @override
  String get aiBuiltinLoginLoadTimeout =>
      'Page load timed out. Check your network and retry.';

  @override
  String get aiBuiltinRetry => 'Retry';

  @override
  String get aiBuiltinReload => 'Reload page';

  @override
  String get aiBuiltinCancel => 'Cancel';

  @override
  String get aiBuiltinContinue => 'Continue';

  @override
  String get aiBuiltinPlatformTitle => 'Choose a provider';

  @override
  String get aiBuiltinPlatformSearchHint => 'Search providers';

  @override
  String get aiBuiltinPlatformEmpty =>
      'No providers available. You can enter a key manually.';

  @override
  String aiBuiltinPlatformMeta(int groups, int models) {
    return '$groups groups · $models models';
  }

  @override
  String get aiBuiltinGroupTitle => 'Choose a group';

  @override
  String get aiBuiltinGroupSearchHint => 'Search groups';

  @override
  String get aiBuiltinGroupEmpty =>
      'No groups under this provider. Go back and pick another provider.';

  @override
  String get aiBuiltinMonitorHint =>
      'Groups differ a lot in stability. Check the channel status first and pick the group with the most green (online) nodes.';

  @override
  String get aiBuiltinMonitorOpen => 'Channel status';

  @override
  String get aiBuiltinGroupExclusive => 'Exclusive';

  @override
  String aiBuiltinGroupMeta(String rate, int count) {
    return 'rate x$rate · $count models';
  }

  @override
  String get aiBuiltinModelTitle => 'Choose a model';

  @override
  String get aiBuiltinModelSearchHint => 'Search models';

  @override
  String get aiBuiltinModelEmpty =>
      'No model in this group. Go back and pick another group.';

  @override
  String get aiBuiltinCopyKey => 'Copy key';

  @override
  String get aiBuiltinKeyCopied => 'Key copied';

  @override
  String get aiBuiltinFinish => 'Done';

  @override
  String get aiBuiltinCreateInWeb => 'Create manually on the web';

  @override
  String get aiBuiltinWalletTitle => 'Account credit';

  @override
  String get aiBuiltinWalletBalance => 'Current credit';

  @override
  String get aiBuiltinWalletLow =>
      'Credit is low. Top up soon or requests will start failing.';

  @override
  String get aiBuiltinWalletGetCredit => 'Get credit';

  @override
  String get aiBuiltinWalletRedeem => 'Redeem code';

  @override
  String get aiBuiltinWalletRefresh => 'Refresh credit';

  @override
  String get aiBuiltinWalletFailed => 'Failed to load credit';

  @override
  String get aiBuiltinWalletRelogin => 'Sign in again';

  @override
  String get aiBuiltinWalletRedeemTitle => 'Redeem code';

  @override
  String get aiBuiltinWalletRedeemHint => 'Enter the redeem code';

  @override
  String get aiBuiltinWalletRedeemConfirm => 'Redeem';

  @override
  String get aiBuiltinWalletRedeemSuccess => 'Redeemed. Credit refreshed.';

  @override
  String aiBuiltinWalletRedeemFailed(String message) {
    return 'Redeem failed: $message';
  }

  @override
  String get aiConfigGetKey => 'Get Key';

  @override
  String get aiBuiltinGetKey => 'One-tap get key';

  @override
  String get aiBuiltinGroupUnbound => 'Group: not bound';

  @override
  String aiBuiltinCurrentGroup(String name) {
    return 'Group: $name';
  }

  @override
  String get aiBuiltinChangeGroup => 'Change group';

  @override
  String get aiBuiltinChangeGroupNoKey => 'Get a key before changing group';

  @override
  String aiBuiltinChangeGroupSuccess(String name) {
    return 'Switched to $name';
  }

  @override
  String aiBuiltinChangeGroupNeedModel(String name) {
    return 'Switched to $name, please pick a model again';
  }

  @override
  String aiBuiltinChangeGroupFailed(String message) {
    return 'Failed to change group: $message';
  }

  @override
  String get aiCancel => 'Cancel';

  @override
  String get chatPromptTitle => 'Reusable prompts';

  @override
  String get chatPromptAdd => 'New prompt';

  @override
  String get chatPromptEdit => 'Edit prompt';

  @override
  String get chatPromptDelete => 'Delete prompt';

  @override
  String chatPromptDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get chatPromptInsert => 'Insert';

  @override
  String get chatPromptEmpty => 'No saved prompts yet. Tap + to create one.';

  @override
  String get chatPromptLoading => 'Loading prompts…';

  @override
  String get chatPromptSaved => 'Prompt saved';

  @override
  String get chatPromptDeleted => 'Prompt deleted';

  @override
  String get chatPromptName => 'Title';

  @override
  String get chatPromptNameHint => 'Optional, defaults to the first line';

  @override
  String get chatPromptContent => 'Content';

  @override
  String get chatPromptContentHint => 'Enter the prompt text to reuse';

  @override
  String get chatPromptContentRequired => 'Prompt content cannot be empty';
}
