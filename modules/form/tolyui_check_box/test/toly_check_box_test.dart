import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui_check_box/tolyui_check_box.dart';

void main() {
  testWidgets('默认选中颜色保持蓝色', _defaultColor);
  testWidgets('品牌色同时用于选中和半选，不影响值回调', _brandColor);
  testWidgets('悬浮使用品牌色，禁用边框保持原样', _hoverColor);
}

Future<void> _pump(WidgetTester tester, TolyCheckBox checkbox) =>
    tester.pumpWidget(MaterialApp(home: Center(child: checkbox)));

BoxDecoration _decoration(WidgetTester tester) => tester
    .widget<Container>(find
        .descendant(
          of: find.byType(TolyCheckBox),
          matching: find.byWidgetPredicate(_decoratedContainer),
        )
        .first)
    .decoration! as BoxDecoration;

bool _decoratedContainer(Widget widget) =>
    widget is Container && widget.decoration is BoxDecoration;

Future<void> _defaultColor(WidgetTester tester) async {
  await _pump(tester, const TolyCheckBox(value: true));
  expect(_decoration(tester).color, Colors.blue);
}

Future<void> _brandColor(WidgetTester tester) async {
  bool? changed;
  void onChanged(bool value) => changed = value;
  await _pump(
      tester,
      TolyCheckBox(
          value: true, activeColor: Colors.purple, onChanged: onChanged));
  expect(_decoration(tester).color, Colors.purple);
  await tester.tap(find.byType(TolyCheckBox));
  expect(changed, isFalse);
  await _pump(
      tester,
      const TolyCheckBox(
          value: false, indeterminate: true, activeColor: Colors.purple));
  expect(_decoration(tester).color, Colors.purple);
}

Future<void> _hoverColor(WidgetTester tester) async {
  void onChanged(bool value) {}
  await _pump(
      tester,
      TolyCheckBox(
          value: false, activeColor: Colors.purple, onChanged: onChanged));
  final TestGesture mouse =
      await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(find.byType(TolyCheckBox)));
  await tester.pump();
  expect((_decoration(tester).border! as Border).top.color, Colors.purple);
  await _pump(
      tester, const TolyCheckBox(value: false, activeColor: Colors.purple));
  expect((_decoration(tester).border! as Border).top.color,
      const Color(0xffe4e7ed));
  await mouse.removePointer();
}
