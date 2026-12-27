import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui/tolyui.dart';

void main() {
  testWidgets('页码弹层兼容全宽按钮主题并返回去重后的索引', _verifyPageRange);
}

Future<void> _verifyPageRange(WidgetTester tester) async {
  TolyPageRange? range;

  Future<void> openPicker(BuildContext context) async {
    range = await showTolyPageRangePicker(context: context, pageCount: 50);
  }

  Widget buildEntry(BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () => openPicker(context),
          child: const Text('选择'),
        ),
      );

  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
        ),
      ),
    ),
    home: Builder(builder: buildEntry),
  ));
  await tester.tap(find.text('选择'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);

  for (final String key in ['1', ',', '3', '–', '5', ',', '8']) {
    await tester.tap(find.text(key));
    await tester.pump();
  }
  final TextField field = tester.widget(find.byType(TextField));
  final TextEditingController controller = field.controller!;
  expect(controller.text, '1, 3–5, 8');
  expect(controller.selection.baseOffset, controller.text.length);
  expect(field.focusNode?.hasFocus, isTrue);
  expect(field.keyboardType, TextInputType.none);

  controller.selection = const TextSelection.collapsed(offset: 6);
  await tester.tap(find.bySemanticsLabel('退格'));
  await tester.pump();
  expect(controller.text, '1, 3–, 8');
  await tester.tap(find.text('5'));
  await tester.pump();
  expect(controller.text, '1, 3–5, 8');

  await tester.tap(find.text('应用'));
  await tester.pumpAndSettle();
  expect(range?.indices, {0, 2, 3, 4, 7});
}
