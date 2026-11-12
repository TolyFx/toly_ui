import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import 'toly_tree_item_style.dart';
import 'toly_tree_v2_types.dart';

/// 通用桌面树节点行，统一展示、点击、展开和悬浮操作区域。
class TolyTreeItem<T> extends StatelessWidget {
  const TolyTreeItem({
    required this.details,
    required this.label,
    this.leading,
    this.expansionIndicator,
    this.trailing,
    this.actions,
    this.onDoubleClick,
    this.labelWidget,
    this.interactionEnabled = true,
    this.style = const TolyTreeItemStyle(),
    super.key,
  });

  /// 树组件提供的状态和标准操作，业务不再重新实现行内手势。
  final TolyTreeItemDetails<T> details;

  /// 节点名称。
  final String label;

  /// 自定义名称内容，例如原位编辑框；为空时使用标准文字。
  final Widget? labelWidget;

  /// 编辑时关闭行选择与双击，名称输入框仍可独立响应。
  final bool interactionEnabled;

  /// 可选的展开指示图形，点击区域与展开行为仍由树行负责。
  final Widget? expansionIndicator;

  /// 可选的业务图标，默认继承当前行的图标主题。
  final Widget? leading;

  /// 常驻尾部内容，例如数量或状态。
  final Widget? trailing;

  /// 悬浮时展示的操作入口，隐藏时不占宽度也不接收点击。
  final Widget? actions;

  /// 两次快速点击的操作；首击立即选择，不等待 Flutter 双击手势判定。
  final VoidCallback? onDoubleClick;

  /// 不包含业务规则的节点行外观。
  final TolyTreeItemStyle style;

  /// 按拖放、选中、悬浮优先级计算背景，透明色保留 RGB 避免闪黑。
  Color _background(Color accent) {
    if (details.isDropTarget) return accent.withValues(alpha: 0.17);
    if (details.isSelected) {
      return accent.withValues(alpha: details.isHovered ? 0.14 : 0.10);
    }
    return details.isHovered
        ? style.hoverColor
        : style.hoverColor.withValues(alpha: 0);
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).colorScheme.primary;
    final bool active = details.isSelected && !details.isDropTarget;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: style.margin,
      child: MouseRegion(
        cursor: details.node.selectable
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: Semantics(
          selected: details.isSelected,
          child: _TreeClickRegion(
            onTap: details.node.selectable && interactionEnabled
                ? details.onTap
                : null,
            onDoubleClick: details.node.selectable && interactionEnabled
                ? onDoubleClick
                : null,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : style.hoverDuration,
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.only(
                left: style.startPadding + details.depth * style.indent,
              ),
              decoration: BoxDecoration(
                color: _background(accent),
                borderRadius: BorderRadius.circular(style.radius),
              ),
              child: IconTheme.merge(
                data: IconThemeData(
                  size: style.iconSize,
                  color: active ? accent : style.iconColor,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildExpansion(active ? accent : style.expandColor),
                    if (leading != null) ...[
                      Center(child: leading),
                      SizedBox(width: style.iconGap),
                    ],
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child:
                            labelWidget ??
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style.labelStyle.copyWith(
                                color: active ? accent : style.labelStyle.color,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : style.labelStyle.fontWeight,
                              ),
                            ),
                      ),
                    ),
                    if (trailing != null)
                      Center(
                        child: DefaultTextStyle(
                          style: style.trailingStyle.copyWith(
                            color: active ? accent : style.trailingStyle.color,
                          ),
                          child: trailing!,
                        ),
                      ),
                    if (actions != null)
                      Visibility(
                        visible: details.isHovered,
                        maintainState: true,
                        maintainAnimation: true,
                        child: actions!,
                      ),
                    if (actions == null || !details.isHovered)
                      SizedBox(width: style.endPadding),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 展开入口占满行高，叶节点的占位区域仍由整行点击负责选择。
  Widget _buildExpansion(Color color) {
    if (details.node.isLoading) {
      return SizedBox(
        width: style.expandWidth,
        child: const Center(
          child: SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (details.node.isLeaf == true) return SizedBox(width: style.expandWidth);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: details.onToggleExpansion,
        child: SizedBox(
          width: style.expandWidth,
          child:
              expansionIndicator ??
              Icon(
                details.isExpanded
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_right_rounded,
                size: 16,
                color: color,
              ),
        ),
      ),
    );
  }
}

/// 用指针时间戳识别连续点击，保留单击立即响应的桌面体验。
class _TreeClickRegion extends StatefulWidget {
  const _TreeClickRegion({required this.child, this.onTap, this.onDoubleClick});

  /// 原有节点行内容。
  final Widget child;

  /// 首击或独立点击立即执行的操作。
  final VoidCallback? onTap;

  /// 第二次快速点击替代单击执行的操作。
  final VoidCallback? onDoubleClick;

  @override
  State<_TreeClickRegion> createState() => _TreeClickRegionState();
}

class _TreeClickRegionState extends State<_TreeClickRegion> {
  /// 当前按下事件的单调时间戳，测试与原生指针使用同一时间来源。
  Duration _pressTime = Duration.zero;

  /// 上一次成功点击的时间；拖拽和取消不记录为点击。
  Duration? _lastClickTime;

  /// 上次点击的位置，防止移动到行内其他区域时误判双击。
  Offset? _lastClickPosition;

  void _trackPress(PointerDownEvent event) {
    if (event.buttons == kPrimaryButton) _pressTime = event.timeStamp;
  }

  /// 成功完成第二次近距离点击时重命名，首击没有延迟。
  void _click(TapUpDetails details) {
    final Duration? previous = _lastClickTime;
    final Duration interval = _pressTime - (previous ?? Duration.zero);
    final bool repeated =
        widget.onDoubleClick != null &&
        previous != null &&
        interval > Duration.zero &&
        interval <= const Duration(milliseconds: 300) &&
        (details.globalPosition - _lastClickPosition!).distance <= 18;
    if (repeated) {
      _lastClickTime = null;
      _lastClickPosition = null;
      widget.onDoubleClick!();
      return;
    }
    _lastClickTime = _pressTime;
    _lastClickPosition = details.globalPosition;
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _trackPress,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: widget.onTap == null ? null : _click,
      child: widget.child,
    ),
  );
}
