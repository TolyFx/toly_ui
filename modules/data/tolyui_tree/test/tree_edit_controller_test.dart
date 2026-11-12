import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui_tree/toly_tree.dart';

void main() {
  test('单一编辑会话互斥，旧会话结束不能影响同 ID 新会话', () {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    expect(controller.beginRename(id: 'note', value: '文本', initialName: '记录'),
        isTrue);
    final TolyTreeEditSession<String> old = controller.session!;
    expect(controller.beginCreate(id: 'draft', value: '', initialName: '未命名'),
        isFalse);
    controller.finish(old);
    expect(controller.beginRename(id: 'note', value: '文本', initialName: '新记录'),
        isTrue);
    controller.finish(old);
    expect(controller.session!.initialName, '新记录');
  });

  test('保存期间禁止取消和新建，成功后可结束并开启新建草稿', () async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    final Completer<void> pending = Completer<void>();
    Future<void> save(TolyTreeEditSession<String> session, String name) =>
        pending.future;
    controller.beginRename(id: 'note', value: '文本', initialName: '记录');
    final TolyTreeEditSession<String> session = controller.session!;
    final Future<void> saving = controller.save(session, '新标题', save);
    expect(controller.isSaving, isTrue);
    controller.finish(session);
    expect(controller.session, same(session));
    expect(controller.beginCreate(id: 'draft', value: '', initialName: '新记录'),
        isFalse);
    pending.complete();
    await saving;
    expect(controller.isSaving, isFalse);
    controller.finish(session);
    expect(
        controller.beginCreate(
            id: 'draft', value: '', initialName: '新记录', parentId: 'folder'),
        isTrue);
    expect(controller.session!.isNew, isTrue);
    expect(controller.session!.parentId, 'folder');
  });

  test('保存失败保留会话并恢复可提交状态', () async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    addTearDown(controller.dispose);
    Future<void> fail(TolyTreeEditSession<String> session, String name) async {
      throw StateError('写入失败');
    }

    controller.beginRename(id: 'note', value: '文本', initialName: '记录');
    final TolyTreeEditSession<String> session = controller.session!;
    await expectLater(controller.save(session, '新标题', fail), throwsStateError);
    expect(controller.isSaving, isFalse);
    expect(controller.session, same(session));
  });

  test('保存期间销毁控制器，完成后不通知已释放的监听器', () async {
    final TolyTreeEditController<String> controller =
        TolyTreeEditController<String>();
    final Completer<void> pending = Completer<void>();
    Future<void> save(TolyTreeEditSession<String> session, String name) =>
        pending.future;
    controller.beginRename(id: 'note', value: '文本', initialName: '记录');
    final Future<void> saving =
        controller.save(controller.session!, '新标题', save);
    controller.dispose();
    pending.complete();
    await saving;
  });
}
