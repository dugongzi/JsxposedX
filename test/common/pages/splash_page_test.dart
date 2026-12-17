import 'dart:async';

import 'package:JsxposedX/common/pages/splash_page.dart';
import 'package:JsxposedX/common/widgets/app_bootstrap.dart';
import 'package:JsxposedX/core/providers/status_management_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/runtime/ai_chat_runtime_provider.dart';
import 'package:JsxposedX/features/project/presentation/providers/project_action_provider.dart';
import 'package:JsxposedX/features/project/presentation/providers/project_query_provider.dart';
import 'package:JsxposedX/generated/status_management.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  testWidgets(
    'ignores a version result delivered after leaving the splash page',
    (tester) async {
      final packageInfo = Completer<Map<String, dynamic>>();
      const channel = MethodChannel('dev.fluttercommunity.plus/package_info');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) => packageInfo.future,
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      });
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            aiChatRuntimeStatusProvider.overrideWith((ref) async => false),
            isHookProvider.overrideWith((ref) async => true),
            isRootProvider.overrideWith(_TestRoot.new),
            isFridaProvider.overrideWith(_TestFrida.new),
            initProjectProvider.overrideWith((ref) async {}),
            projectsProvider.overrideWith((ref) async => []),
          ],
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              localizationsDelegates: AppBootstrap.localizationsDelegates,
              supportedLocales: AppBootstrap.supportedLocales,
              home: const SplashPage(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      packageInfo.complete({
        'appName': 'JsxposedX',
        'packageName': 'com.jsxposed.x',
        'version': '6.1.3',
        'buildNumber': '613',
      });
      await tester.pump();
      await tester.pump(const Duration(seconds: 7));

      expect(tester.takeException(), isNull);
    },
  );
}

class _TestRoot extends IsRoot {
  @override
  Future<bool> build() async => false;
}

class _TestFrida extends IsFrida {
  @override
  Future<FridaStatusData> build() async =>
      FridaStatusData(status: false, type: -1);
}
