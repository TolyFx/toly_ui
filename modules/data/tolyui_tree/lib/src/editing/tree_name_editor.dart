import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 保存名称的异步业务入口，异常保留输入框供用户修改或重试。
typedef TolyTreeSaveName = Future<void> Function(String name);

/// 业务提供错误展示文案，组件只保留原始异常。
typedef TolyTreeNameErrorText = String Function(Object error);

/// 树节点原位编辑，回车或失焦保存，Esc 取消。
class TolyTreeNameEditor extends StatefulWidget {
  const TolyTreeNameEditor({
    required this.initial,
    required this.onSave,
    required this.onFinished,
    this.saveUnchanged = false,
    this.maxLength = 60,
    this.style,
    this.emptyMessage = '名称不能为空',
    this.errorText,
    super.key,
  });

  /// 名称长度限制与样式由业务按场景配置。
  final int? maxLength;
  final TextStyle? style;

  /// 空名称校验文案，保存接口的其他错误原样交还用户。
  final String emptyMessage;

  /// 保存失败按当前业务资源解释，未注入时兼容原始诊断。
  final TolyTreeNameErrorText? errorText;

  /// 进入编辑时的显示名称。
  final String initial;

  /// 持久化名称，仅成功后退出编辑。
  final TolyTreeSaveName onSave;

  /// 保存完成或取消后恢复名称展示。
  final VoidCallback onFinished;

  /// 新建节点即使沿用默认名称也需要持久化，重命名默认忽略相同名称。
  final bool saveUnchanged;

  @override
  State<TolyTreeNameEditor> createState() => _TolyTreeNameEditorState();
}

class _TolyTreeNameEditorState extends State<TolyTreeNameEditor> {
  /// 输入草稿在整个编辑周期内保持。
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  /// 独立焦点负责失焦保存及取消键，不影响树的键盘操作。
  late final FocusNode _focus = FocusNode(onKeyEvent: _handleKey);

  /// 保存期间防止回车和失焦重复提交。
  bool _saving = false;

  /// 结束后忽略焦点变化，防止取消后误提交。
  bool _finished = false;

  /// 无效输入或保存失败时展示原因。
  Object? _failure;

  /// 空名称随宿主当前文案显示，不缓存某一种语言。
  bool _empty = false;

  String? get _error => _empty
      ? widget.emptyMessage
      : _failure == null
          ? null
          : widget.errorText?.call(_failure!) ?? '$_failure';

  @override
  void initState() {
    super.initState();
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );
    _focus.addListener(_focusChanged);
    // 树已持有焦点时 autofocus 不会抢占，原位编辑须主动接管焦点。
    WidgetsBinding.instance.addPostFrameCallback(_requestEditingFocus);
  }

  void _requestEditingFocus(Duration time) {
    if (mounted && !_finished) _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _controller.dispose();
    // 收起父目录或移除节点后释放编辑标识，不在树构建期间更新状态。
    WidgetsBinding.instance.addPostFrameCallback(_notifyRemoved);
    super.dispose();
  }

  void _notifyRemoved(Duration time) {
    if (!_finished) _finish();
  }

  void _focusChanged() {
    if (!_focus.hasFocus) _save();
  }

  void _submitted(String value) => _save();
  void _tapOutside(PointerDownEvent event) => _save();

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      if (!_saving) _finish();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onFinished();
  }

  /// 相同名称直接结束；失败时保留草稿和焦点。
  Future<void> _save() async {
    if (_saving || _finished || !mounted) return;
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _empty = true);
      _focus.requestFocus();
      return;
    }
    if (name == widget.initial && !widget.saveUnchanged) {
      _finish();
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(name);
      if (mounted) _finish();
    } catch (error) {
      if (!mounted) return;
      void showFailure() {
        _saving = false;
        _empty = false;
        _failure = error;
      }

      setState(showFailure);
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color borderColor = _error == null
        ? Theme.of(context).colorScheme.primary
        : const Color(0xFFD84C4C);
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: borderColor),
    );
    return Tooltip(
      message: _error ?? '',
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        readOnly: _saving,
        maxLength: widget.maxLength,
        style: widget.style ?? const TextStyle(fontSize: 12),
        textInputAction: TextInputAction.done,
        onSubmitted: _submitted,
        onTapOutside: _tapOutside,
        decoration: InputDecoration(
          isDense: true,
          counterText: '',
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 3,
          ),
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}
