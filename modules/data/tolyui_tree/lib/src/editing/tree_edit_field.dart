import 'package:flutter/widgets.dart';

import 'tree_edit_controller.dart';
import 'tree_name_editor.dart';

/// 将编辑会话绑定到名称输入框；业务只提供保存动作。
class TolyTreeEditField<T> extends StatelessWidget {
  const TolyTreeEditField(
      {required this.controller,
      required this.session,
      required this.onSave,
      this.maxLength = 60,
      this.emptyMessage = '名称不能为空',
      this.errorText,
      super.key});

  final TolyTreeEditController<T> controller;
  final TolyTreeEditSession<T> session;
  final TolyTreeSaveEdit<T> onSave;
  final int? maxLength;

  /// 小型业务文案由宿主注入，不让通用树依赖国际化资源。
  final String emptyMessage;

  /// 原始保存错误在构建时按宿主当前语言解释。
  final TolyTreeNameErrorText? errorText;

  Future<void> _save(String name) => controller.save(session, name, onSave);
  void _finish() => controller.finish(session, afterSave: true);

  @override
  Widget build(BuildContext context) => TolyTreeNameEditor(
      initial: session.initialName,
      saveUnchanged: session.isNew,
      maxLength: maxLength,
      emptyMessage: emptyMessage,
      errorText: errorText,
      onSave: _save,
      onFinished: _finish);
}
