import 'package:flutter/material.dart';

/// 提示面板的按钮配置。
@immutable
class TolyPromptAction {
  const TolyPromptAction({required this.label, required this.onPressed});

  /// 按钮文字。
  final String label;

  /// 按下时交给宿主处理；为空时按钮禁用。
  final VoidCallback? onPressed;
}

/// 提示面板可选的复选项，由宿主持有选中状态。
@immutable
class TolyPromptOption {
  const TolyPromptOption({
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  /// 复选项的文字和无障碍标签。
  final String label;

  /// 当前选中状态。
  final bool checked;

  /// 状态变化时通知宿主；为空时禁用修改。
  final ValueChanged<bool>? onChanged;
}

/// 提示面板的样式参数。
@immutable
class TolyPromptPanelStyle {
  const TolyPromptPanelStyle({
    this.accentColor,
    this.descriptionFontSize = 16,
    this.verticalGap = 22,
    this.maxWidth = 328,
  })  : assert(descriptionFontSize > 0),
        assert(verticalGap >= 0),
        assert(maxWidth >= 100);

  /// 图标、主操作和选中态共用的强调色，默认来自主题。
  final Color? accentColor;

  /// 说明文字字号，仍遵循系统的文字缩放。
  final double descriptionFontSize;

  /// 标题、说明与按钮之间的基础间距。
  final double verticalGap;

  /// 在宽布局中允许的面板最大宽度。
  final double maxWidth;
}
