/// 实现 TolyUI 三态复选框及其交互状态。
library;

import 'package:flutter/material.dart';

class TolyCheckBox extends StatefulWidget {
  /// 选中、半选及悬浮边框的品牌色，默认保持原有蓝色。
  final Color activeColor;
  final bool value;
  final Widget? label;
  final bool indeterminate;
  final double labelSpacing;
  final double size;
  final BorderRadius? borderRadius;
  final ValueChanged<bool>? onChanged;

  const TolyCheckBox({
    super.key,
    required this.value,
    this.activeColor = Colors.blue,
    this.indeterminate = false,
    this.label,
    this.labelSpacing = 6,
    this.size = 16,
    this.borderRadius,
    this.onChanged,
  });

  @override
  State<TolyCheckBox> createState() => _TolyCheckBoxState();
}

class _TolyCheckBoxState extends State<TolyCheckBox> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (widget.indeterminate) {
      child = indeterminateState();
    } else if (widget.value) {
      child = select();
    } else {
      child = unselect();
    }

    if (widget.label != null) {
      child = Wrap(
        spacing: widget.labelSpacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [child, widget.label!],
      );
    }

    return MouseRegion(
      onExit: widget.onChanged != null
          ? (_) => setState(() => _hover = false)
          : null,
      onEnter: widget.onChanged != null
          ? (_) => setState(() => _hover = true)
          : null,
      cursor: widget.onChanged != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onChanged != null
            ? () => widget.onChanged!(!widget.value)
            : null,
        child: child,
      ),
    );
  }

  Widget select() {
    return Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: widget.activeColor,
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(widget.size * 0.125)),
      child: Icon(
        Icons.check,
        size: widget.size * 0.75,
        color: Colors.white,
      ),
    );
  }

  Widget indeterminateState() {
    return Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: widget.activeColor,
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(widget.size * 0.125)),
      child: Container(
        width: widget.size * 0.5,
        height: 2,
        color: Colors.white,
      ),
    );
  }

  Widget unselect() {
    Color borderColor;
    if (widget.onChanged == null) {
      borderColor = Color(0xffe4e7ed); // 禁用状态边框色
    } else {
      borderColor = _hover ? widget.activeColor : Color(0xffdcdfe6);
    }

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
          color: widget.onChanged == null
              ? Color(0xfff5f7fa)
              : Colors.white, // 禁用状态背景色
          border: Border.all(color: borderColor, width: 1),
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(widget.size * 0.125)),
    );
  }
}
