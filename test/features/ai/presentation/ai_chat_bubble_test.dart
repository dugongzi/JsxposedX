import 'package:JsxposedX/common/widgets/app_bootstrap.dart';
import 'package:JsxposedX/features/ai/presentation/widgets/ai_chat_bubble/ai_chat_bubble.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_markdown/zuraffa_markdown.dart';

void main() {
  testWidgets('streaming markdown and dialog inherit the dark Chinese app', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: FlutterSmartDialog.init(),
        theme: ThemeData.dark(),
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: AppBootstrap.localizationsDelegates,
        supportedLocales: AppBootstrap.supportedLocales,
        home: const Scaffold(
          body: AiChatBubble(
            content: 'Hello **world**',
            role: 'assistant',
            streaming: true,
          ),
        ),
      ),
    );
    await tester.pump();

    final paragraph = find.descendant(
      of: find.byType(MarkdownBody),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Hello world'),
      ),
    );
    expect(paragraph, findsOneWidget);
    final cursor = find.descendant(of: find.byType(MarkdownBody), matching: find.text('▌'));
    expect(cursor, findsOneWidget);
    final textBounds = tester.getRect(paragraph);
    final cursorBounds = tester.getRect(cursor);
    expect(cursorBounds.center.dy, inInclusiveRange(textBounds.top, textBounds.bottom));
    expect(cursorBounds.left, greaterThanOrEqualTo(textBounds.right - 1));

    final closed = SmartDialog.show<void>(
      useAnimation: false,
      builder: (context) => DatePickerDialog(
        initialDate: DateTime(2026, 1, 1),
        firstDate: DateTime(2025),
        lastDate: DateTime(2027),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('取消'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(DatePickerDialog))).brightness,
      Brightness.dark,
    );
    final dismiss = SmartDialog.dismiss();
    await tester.pump(const Duration(milliseconds: 500));
    await dismiss;
    await closed;
    expect(tester.takeException(), isNull);
  });
}
