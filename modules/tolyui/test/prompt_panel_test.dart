import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui/tolyui.dart';

void main() {
  testWidgets('宿主控制复选项，并在点击次按钮时获取最新状态', (
    WidgetTester tester,
  ) async {
    bool checked = false;
    bool? skipped;
    bool confirmed = false;

    Widget buildPanel(BuildContext context, StateSetter setState) {
      return TolyPromptPanel(
        title: '设置登录密码',
        description: '稍后也可以在设置里添加。',
        icon: const Icon(Icons.lock_outline_rounded),
        option: TolyPromptOption(
          label: '下次不再提醒',
          checked: checked,
          onChanged: (bool value) => setState(() => checked = value),
        ),
        primaryAction: TolyPromptAction(
          label: '设置密码',
          onPressed: () => confirmed = true,
        ),
        secondaryAction: TolyPromptAction(
          label: '稍后设置',
          onPressed: () => skipped = checked,
        ),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        home:
            Scaffold(body: Center(child: StatefulBuilder(builder: buildPanel))),
      ),
    );
    await tester.tap(find.text('下次不再提醒'));
    await tester.pumpAndSettle();

    expect(tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue);
    await tester.tap(find.text('稍后设置'));
    expect(skipped, isTrue);
    await tester.tap(find.text('设置密码'));
    expect(confirmed, isTrue);
  });

  testWidgets('窄屏大字号时操作纵向排列，未配置的复选项不显示', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 260,
                child: TolyPromptPanel(
                  title: '开启消息通知',
                  description: '切到后台后，仍能及时收到新消息。',
                  icon: const Icon(Icons.notifications_none_rounded),
                  primaryAction:
                      const TolyPromptAction(label: '开启通知', onPressed: null),
                  secondaryAction:
                      const TolyPromptAction(label: '暂不开启', onPressed: null),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(CheckboxListTile), findsNothing);
    expect(
      tester.getTopLeft(find.text('开启通知')).dy,
      greaterThan(tester.getTopLeft(find.text('暂不开启')).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
