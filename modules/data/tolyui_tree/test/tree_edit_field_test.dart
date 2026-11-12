import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui_tree/toly_tree.dart';

void main() {
  testWidgets('保存时编辑行被移除，完成后释放会话而不残留编辑锁', (WidgetTester tester) async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    final Completer<void> pending = Completer<void>();
    Future<void> save(TolyTreeEditSession<String> session, String name) =>
        pending.future;
    controller.beginCreate(id: 'note', value: '正文', initialName: '标题');
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TolyTreeEditField<String>(
                controller: controller,
                session: controller.session!,
                onSave: save))));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(controller.isSaving, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(controller.isEditing, isTrue);
    pending.complete();
    await tester.pumpAndSettle();
    expect(controller.isEditing, isFalse);
    expect(controller.isSaving, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('纯文本数据接入编辑器，默认新建名称也会保存并结束会话', (WidgetTester tester) async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    String? savedName;
    String? savedBody;
    Future<void> save(TolyTreeEditSession<String> session, String name) async {
      savedName = name;
      savedBody = session.value;
    }

    Widget editor(BuildContext context, Widget? child) {
      final TolyTreeEditSession<String>? session = controller.session;
      if (session == null) return const Text('编辑结束');
      return TolyTreeEditField<String>(
          controller: controller, session: session, onSave: save);
    }

    controller.beginCreate(id: 'note', value: '正文内容', initialName: '未命名记录');
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ListenableBuilder(listenable: controller, builder: editor))));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(savedName, '未命名记录');
    expect(savedBody, '正文内容');
    expect(controller.isEditing, isFalse);
    expect(find.text('编辑结束'), findsOneWidget);
  });

  testWidgets('纯文本节点按 Esc 取消，不写入正文或名称', (WidgetTester tester) async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    int saved = 0;
    Future<void> save(TolyTreeEditSession<String> session, String name) async {
      saved++;
    }

    Widget editor(BuildContext context, Widget? child) {
      final TolyTreeEditSession<String>? session = controller.session;
      if (session == null) return const SizedBox.shrink();
      return TolyTreeEditField<String>(
          controller: controller, session: session, onSave: save);
    }

    controller.beginRename(id: 'note', value: '正文', initialName: '标题');
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ListenableBuilder(listenable: controller, builder: editor))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '另一个标题');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(saved, 0);
    expect(controller.isEditing, isFalse);
  });
}
