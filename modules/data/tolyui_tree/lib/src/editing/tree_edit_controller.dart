import 'package:flutter/foundation.dart';

/// 业务负责保存名称及数据，组件只管理交互会话。
typedef TolyTreeSaveEdit<T> = Future<void> Function(
    TolyTreeEditSession<T> session, String name);

enum TolyTreeEditKind { create, rename }

/// 会话身份按实例隔离，旧输入框销毁不能结束后续同 ID 的编辑。
class TolyTreeEditSession<T> {
  const TolyTreeEditSession(
      {required this.id,
      required this.value,
      required this.initialName,
      required this.kind,
      this.parentId});

  final String id;
  final T value;
  final String initialName;
  final TolyTreeEditKind kind;
  final String? parentId;
  bool get isNew => kind == TolyTreeEditKind.create;
}

/// 目录树与文本记录树共用的单一编辑会话，独立于数据模型及持久化方式。
class TolyTreeEditController<T> extends ChangeNotifier {
  TolyTreeEditSession<T>? _session;
  bool _saving = false;

  /// 编辑行被折叠或移除时，待正在执行的保存结束后释放会话。
  bool _finishAfterSave = false;
  bool _disposed = false;

  TolyTreeEditSession<T>? get session => _session;
  String? get editingId => _session?.id;
  bool get isSaving => _saving;
  bool get isEditing => _session != null;

  bool beginRename(
          {required String id,
          required T value,
          required String initialName}) =>
      _begin(TolyTreeEditSession<T>(
          id: id,
          value: value,
          initialName: initialName,
          kind: TolyTreeEditKind.rename));

  bool beginCreate(
          {required String id,
          required T value,
          required String initialName,
          String? parentId}) =>
      _begin(TolyTreeEditSession<T>(
          id: id,
          value: value,
          initialName: initialName,
          parentId: parentId,
          kind: TolyTreeEditKind.create));

  bool _begin(TolyTreeEditSession<T> session) {
    if (_disposed || _session != null) return false;
    _session = session;
    notifyListeners();
    return true;
  }

  /// 提交期间阻止切换或取消；异常留给编辑器展示，保留当前会话供重试。
  Future<void> save(TolyTreeEditSession<T> session, String name,
      TolyTreeSaveEdit<T> onSave) async {
    if (_disposed || !identical(_session, session) || _saving) return;
    _saving = true;
    notifyListeners();
    try {
      await onSave(session, name);
    } finally {
      _saving = false;
      if (_finishAfterSave && identical(_session, session)) {
        _session = null;
        _finishAfterSave = false;
      }
      if (!_disposed) notifyListeners();
    }
  }

  void finish(TolyTreeEditSession<T> session, {bool afterSave = false}) {
    if (_disposed || !identical(_session, session)) return;
    if (_saving) {
      if (afterSave) _finishAfterSave = true;
      return;
    }
    _session = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
