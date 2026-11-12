import 'package:flutter/material.dart';

/// 通用树节点行的间距、颜色和文字样式。
class TolyTreeItemStyle {
  const TolyTreeItemStyle({
    this.margin = const EdgeInsets.only(right: 8, bottom: 2),
    this.startPadding = 7,
    this.endPadding = 8,
    this.indent = 12,
    this.expandWidth = 19,
    this.radius = 9,
    this.iconSize = 17,
    this.iconGap = 7,
    this.hoverDuration = const Duration(milliseconds: 120),
    this.hoverColor = const Color(0xFFEEF0F3),
    this.iconColor = const Color(0xFF57616B),
    this.expandColor = const Color(0xFF89919A),
    this.labelStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: Color(0xFF39434D),
    ),
    this.trailingStyle = const TextStyle(
      fontSize: 10,
      color: Color(0xFF9AA0A7),
    ),
  });

  /// 行外边距，留白区域不显示点击指针。
  final EdgeInsetsGeometry margin;

  /// 首层节点的起始边距。
  final double startPadding;

  /// 无悬浮操作时的尾部边距。
  final double endPadding;

  /// 每级节点的缩进。
  final double indent;

  /// 展开控件与叶节点占位宽度。
  final double expandWidth;

  /// 节点背景圆角。
  final double radius;

  /// 业务图标的默认尺寸。
  final double iconSize;

  /// 图标与标题间距。
  final double iconGap;

  /// 悬浮颜色过渡时长，系统减少动画时自动关闭。
  final Duration hoverDuration;

  /// 未选中行的悬浮颜色。
  final Color hoverColor;

  /// 未选中业务图标颜色。
  final Color iconColor;

  /// 展开箭头颜色。
  final Color expandColor;

  /// 未选中标题样式。
  final TextStyle labelStyle;

  /// 常驻尾部内容的默认文字样式。
  final TextStyle trailingStyle;
}
