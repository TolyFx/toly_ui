import 'package:flutter/material.dart';

/// 打开由 [TolyBottomDrawer] 承载的底部抽屉。
Future<T?> showTolyBottomDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool useRootNavigator = false,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    isDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    barrierColor: barrierColor,
    useSafeArea: true,
    isScrollControlled: true,
    enableDrag: false,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
  );
}

/// 只有顶部可以拖动调节高度，正文可自行滚动或响应其他手势。
class TolyBottomDrawer extends StatefulWidget {
  const TolyBottomDrawer({
    required this.header,
    required this.child,
    this.footer,
    this.initialExtent = .70,
    this.maxExtent = .85,
    this.minContentHeight = 0,
    this.showHandle = true,
    this.dragToDismiss = true,
    this.backgroundColor,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(12)),
    this.boxShadow,
    super.key,
  })  : assert(initialExtent > 0 && initialExtent <= maxExtent),
        assert(maxExtent <= 1),
        assert(minContentHeight >= 0);

  /// 固定在顶部的标题区，也是调节高度的拖动区域。
  final Widget header;

  /// 填充标题与底栏之间的正文，可传入独立的滚动视图。
  final Widget child;

  /// 底部安全区上方的固定操作区。
  final Widget? footer;

  /// 初次打开与收回时占可用高度的比例。
  final double initialExtent;

  /// 展开时允许占用的最大高度比例。
  final double maxExtent;

  /// 安全区之外的最小内容高度，仍受最大高度限制。
  final double minContentHeight;

  /// 是否在标题上方绘制拖动提示条。
  final bool showHandle;

  /// 是否允许从默认高度继续下拖关闭。
  final bool dragToDismiss;

  /// 抽屉底色，默认使用当前主题的 surface。
  final Color? backgroundColor;

  /// 抽屉边缘的圆角。
  final BorderRadiusGeometry borderRadius;

  /// 抽屉外部阴影，默认在顶部使用主题阴影色。
  final List<BoxShadow>? boxShadow;

  @override
  State<TolyBottomDrawer> createState() => _TolyBottomDrawerState();
}

class _TolyBottomDrawerState extends State<TolyBottomDrawer> {
  /// 慢拖关闭所需的额外下拉距离。
  static const double _dismissDistance = 72;

  /// 快速下划关闭所需的速度。
  static const double _dismissVelocity = 700;

  /// 标题区拖动确定的高度比例，首次打开采用配置值。
  double? _extent;

  /// 收到最小高度后继续下拉的距离。
  double _dismissOffset = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildDrawer);

  Widget _buildDrawer(BuildContext context, BoxConstraints constraints) {
    final double availableHeight = constraints.maxHeight;
    if (!availableHeight.isFinite || availableHeight <= 0) {
      return const SizedBox.shrink();
    }
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double minExtent =
        ((widget.minContentHeight + bottomInset) / availableHeight)
            .clamp(widget.initialExtent, widget.maxExtent);
    final double extent =
        (_extent ?? minExtent).clamp(minExtent, widget.maxExtent);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: widget.boxShadow ??
            [
              BoxShadow(
                color: colors.shadow.withValues(alpha: .16),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
      ),
      child: Material(
        color: widget.backgroundColor ?? colors.surface,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(colors, availableHeight, minExtent),
              Expanded(child: widget.child),
              if (widget.footer case final Widget footer) footer,
            ],
          ),
        ),
      ),
    );
    return SizedBox(
      height: extent * availableHeight,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _dismissOffset),
        duration: _dismissOffset == 0
            ? const Duration(milliseconds: 180)
            : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: _translateSurface,
        child: surface,
      ),
    );
  }

  Widget _translateSurface(
    BuildContext context,
    double offset,
    Widget? child,
  ) =>
      Transform.translate(offset: Offset(0, offset), child: child);

  Widget _buildHeader(
      ColorScheme colors, double availableHeight, double minExtent) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (DragUpdateDetails details) =>
          _resize(details.delta.dy, availableHeight, minExtent),
      onVerticalDragEnd: _finishDrag,
      onVerticalDragCancel: _resetDismissOffset,
      child: Column(
        children: [
          if (widget.showHandle)
            Padding(
              padding: const EdgeInsets.only(top: 9, bottom: 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.onSurfaceVariant.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const SizedBox(width: 28, height: 3),
              ),
            ),
          widget.header,
        ],
      ),
    );
  }

  /// 从初始高度以内的拖动调整尺寸，越过后跟随手指准备关闭。
  void _resize(double delta, double availableHeight, double minExtent) {
    final double currentExtent = (_extent ?? minExtent).clamp(
      minExtent,
      widget.maxExtent,
    );
    final double nextExtent =
        currentExtent - (delta + _dismissOffset) / availableHeight;
    final double clampedExtent = nextExtent.clamp(minExtent, widget.maxExtent);
    final double dismissOffset = widget.dragToDismiss
        ? (minExtent - nextExtent).clamp(0, minExtent) * availableHeight
        : 0;
    if (currentExtent == clampedExtent && _dismissOffset == dismissOffset) {
      return;
    }
    setState(() {
      _extent = clampedExtent;
      _dismissOffset = dismissOffset;
    });
  }

  /// 释放时超过距离或速度阈值才关闭，短拖动回弹。
  void _finishDrag(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    final bool dismiss = _dismissOffset >= _dismissDistance ||
        (_dismissOffset > 0 && velocity >= _dismissVelocity);
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (dismiss && route is ModalBottomSheetRoute<dynamic> && route.isCurrent) {
      Navigator.pop(context);
    } else {
      _resetDismissOffset();
    }
  }

  void _resetDismissOffset() {
    if (_dismissOffset != 0) setState(() => _dismissOffset = 0);
  }
}
