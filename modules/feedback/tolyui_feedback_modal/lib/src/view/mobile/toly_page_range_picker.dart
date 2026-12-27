import 'package:flutter/material.dart';

/// 页码输入原文用于回显，索引从零开始，null 表示全部页。
typedef TolyPageRange = ({Set<int>? indices, String input});

/// 选择全部页或输入一个或多个页码范围。关闭弹层返回 null。
Future<TolyPageRange?> showTolyPageRangePicker({
  required BuildContext context,
  required int pageCount,
  String initialInput = '',
  String title = '选择页码',
}) {
  assert(pageCount > 0);
  Widget buildSheet(BuildContext context) => _PageRangeSheet(
        pageCount: pageCount,
        initialInput: initialInput,
        title: title,
      );

  return showModalBottomSheet<TolyPageRange>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    barrierColor: Colors.black38,
    constraints: const BoxConstraints(maxWidth: 520),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
    ),
    builder: buildSheet,
  );
}

class _PageRangeSheet extends StatefulWidget {
  const _PageRangeSheet({
    required this.pageCount,
    required this.initialInput,
    required this.title,
  });

  /// 文档总页数。
  final int pageCount;

  /// 上次确认的页码文本。
  final String initialInput;

  /// 居中显示的标题。
  final String title;

  @override
  State<_PageRangeSheet> createState() => _PageRangeSheetState();
}

class _PageRangeSheetState extends State<_PageRangeSheet> {
  /// 单个页码或一个闭区间，支持中文输入法常见的连接符。
  static final RegExp _range = RegExp(r'^(\d+)(?:\s*[-–—－~～]\s*(\d+))?$');

  /// 页码之间可使用英文逗号、中文逗号或顿号。
  static final RegExp _separator = RegExp(r'[,，、]');

  /// 页码输入内容，确认识别范围时解析。
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialInput,
  );

  /// 使用内置键盘时，输入框保留光标与选区。
  final FocusNode _fieldFocus = FocusNode();

  /// 当前输入的校验结果，修改后清除。
  String? _error;

  /// 是否在输入框下方展开页码写法说明。
  bool _showHelp = false;

  /// 将全部页写入输入框，用户仍可以修改后再应用。
  void _fillAllPages() {
    final String input = widget.pageCount == 1 ? '1' : '1–${widget.pageCount}';
    _controller.value = TextEditingValue(
      text: input,
      selection: TextSelection.collapsed(offset: input.length),
    );
    _clearError();
  }

  /// 在当前光标处输入或退格，有选区时替换选区。
  void _editInput(String token, {bool backspace = false}) {
    final TextEditingValue value = _controller.value;
    final TextSelection selection = value.selection;
    int start = selection.isValid ? selection.start : value.text.length;
    final int end = selection.isValid ? selection.end : start;
    if (backspace && start == end) {
      if (start == 0) return;
      start -= value.text.substring(0, start).characters.last.length;
    }
    _controller.value = TextEditingValue(
      text: value.text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    _fieldFocus.requestFocus();
    _clearError();
  }

  void _toggleHelp() => setState(() => _showHelp = !_showHelp);

  /// 校验范围，将去重后的页码转为文档索引。
  void _submit() {
    final String input = _controller.text.trim();
    final Set<int> indices = {};
    for (final String part in input.split(_separator)) {
      final RegExpMatch? match = _range.firstMatch(part.trim());
      if (match == null) {
        _showError('请输入页码或范围，例如 1, 3-5, 8');
        return;
      }
      final int? first = int.tryParse(match[1]!);
      final int? last = int.tryParse(match[2] ?? match[1]!);
      if (first == null ||
          last == null ||
          first < 1 ||
          first > last ||
          last > widget.pageCount) {
        _showError('请输入 1–${widget.pageCount} 之间的页码，范围从小到大');
        return;
      }
      for (int page = first; page <= last; page++) {
        indices.add(page - 1);
      }
    }

    final bool allPages = indices.length == widget.pageCount;
    Navigator.pop<TolyPageRange>(
      context,
      (indices: allPages ? null : indices, input: allPages ? '' : input),
    );
  }

  void _showError(String? message) => setState(() => _error = message);

  void _clearError() {
    if (_error != null) _showError(null);
  }

  @override
  void dispose() {
    _controller.dispose();
    _fieldFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final ButtonStyle quietButtons = ButtonStyle(
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty<Color?>.fromMap({
        WidgetState.pressed: Colors.transparent,
        WidgetState.focused: colors.primary.withValues(alpha: .12),
        WidgetState.hovered: colors.onSurface.withValues(alpha: .06),
        WidgetState.any: Colors.transparent,
      }),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme, quietButtons),
              Divider(
                  height: 1, color: colors.onSurface.withValues(alpha: .10)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: _buildField(theme, quietButtons),
              ),
              if (_showHelp)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      '输入单页 3 或范围 3–5。多个页码用逗号分隔，例如 1, 3–5, 8。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              _buildKeypad(colors, quietButtons),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(ColorScheme colors, ButtonStyle quietButtons) {
    final ButtonStyle numberStyle = TextButton.styleFrom(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      minimumSize: const Size(0, 46),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 23, fontWeight: FontWeight.w500),
      tapTargetSize: MaterialTapTargetSize.padded,
    ).merge(quietButtons);
    final ButtonStyle symbolStyle = numberStyle.copyWith(
      backgroundColor: WidgetStatePropertyAll<Color>(
        colors.onSurface.withValues(alpha: .09),
      ),
    );
    return TextFieldTapRegion(
      child: Semantics(
        label: '快捷输入',
        child: ColoredBox(
          color: Color.alphaBlend(
            colors.onSurface.withValues(alpha: .07),
            colors.surface,
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  _buildDigitRow('123', numberStyle),
                  _buildDigitRow('456', numberStyle),
                  _buildDigitRow('789', numberStyle),
                  _buildBottomRow(numberStyle, symbolStyle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDigitRow(String digits, ButtonStyle style) => Row(
        spacing: 6,
        children: [
          for (final String digit in digits.characters)
            Expanded(child: _buildDigitKey(digit, style)),
        ],
      );

  Widget _buildDigitKey(String digit, ButtonStyle style) => TextButton(
        onPressed: () => _editInput(digit),
        style: style,
        child: Text(digit),
      );

  Widget _buildBottomRow(ButtonStyle numberStyle, ButtonStyle symbolStyle) =>
      Row(
        spacing: 6,
        children: [
          Expanded(
            child: Row(
              spacing: 4,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _editInput(', '),
                    style: symbolStyle,
                    child: const Text(',', semanticsLabel: '逗号'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _editInput('–'),
                    style: symbolStyle,
                    child: const Text('–', semanticsLabel: '范围连接符'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildDigitKey('0', numberStyle)),
          Expanded(
            child: TextButton(
              onPressed: () => _editInput('', backspace: true),
              style: symbolStyle,
              child: const Icon(
                Icons.backspace_outlined,
                size: 20,
                semanticLabel: '退格',
              ),
            ),
          ),
        ],
      );

  Widget _buildHeader(ThemeData theme, ButtonStyle quietButtons) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(64, 12, 64, 11),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '共 ${widget.pageCount} 页',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: CloseButton(
              style: quietButtons,
              onPressed: Navigator.of(context).pop,
            ),
          ),
          PositionedDirectional(
            end: 6,
            child: TextButton(
              onPressed: _submit,
              style: TextButton.styleFrom(
                minimumSize: const Size(52, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ).merge(quietButtons),
              child: const Text('应用'),
            ),
          ),
        ],
      );

  Widget _buildField(ThemeData theme, ButtonStyle quietButtons) {
    final ColorScheme colors = theme.colorScheme;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: colors.onSurface.withValues(alpha: .18)),
    );
    return Semantics(
      label: '页码',
      child: TextField(
        controller: _controller,
        focusNode: _fieldFocus,
        keyboardType: TextInputType.none,
        autocorrect: false,
        enableSuggestions: false,
        textInputAction: TextInputAction.done,
        onEditingComplete: _submit,
        onChanged: (_) => _clearError(),
        decoration: InputDecoration(
          filled: true,
          fillColor: colors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          hintText: '例如 1, 3–5, 8',
          suffixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: _fillAllPages,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    textStyle: const TextStyle(fontSize: 12),
                  ).merge(quietButtons),
                  child: const Text('全部页'),
                ),
                IconButton(
                  onPressed: _toggleHelp,
                  style: quietButtons,
                  isSelected: _showHelp,
                  icon: const Icon(
                    Icons.help_outline_rounded,
                    size: 17,
                    semanticLabel: '页码输入帮助',
                  ),
                  selectedIcon: const Icon(
                    Icons.help_rounded,
                    size: 17,
                    semanticLabel: '收起页码输入帮助',
                  ),
                ),
              ],
            ),
          ),
          errorText: _error,
          errorMaxLines: 2,
          enabledBorder: border,
          focusedBorder:
              border.copyWith(borderSide: BorderSide(color: colors.primary)),
          errorBorder:
              border.copyWith(borderSide: BorderSide(color: colors.error)),
          focusedErrorBorder:
              border.copyWith(borderSide: BorderSide(color: colors.error)),
        ),
      ),
    );
  }
}
