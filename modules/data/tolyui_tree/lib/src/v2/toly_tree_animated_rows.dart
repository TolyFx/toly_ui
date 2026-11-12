import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverLayoutDimensions;

import 'toly_tree_v2_types.dart';

/// 构建逻辑节点行，不将退场中的节点加入键盘导航列表。
typedef TolyAnimatedRowBuilder<T> = Widget Function(
    BuildContext context, TolyTreeVisibleNode<T> row);

/// 在虚拟列表中改变子节点行高，保持其他节点自然位移，支持动画中途反向。
class TolyTreeAnimatedRows<T> extends StatefulWidget {
  const TolyTreeAnimatedRows(
      {super.key,
      required this.rows,
      this.controller,
      required this.itemBuilder,
      required this.itemExtent,
      required this.rowExtent,
      required this.padding,
      required this.duration,
      required this.curve});

  /// 由调用方持有，不随展开和编辑重建而重置滚动位置。
  final ScrollController? controller;
  final List<TolyTreeVisibleNode<T>> rows;
  final TolyAnimatedRowBuilder<T> itemBuilder;
  final double itemExtent;
  final TolyTreeRowExtent<T>? rowExtent;
  final EdgeInsetsGeometry padding;
  final Duration duration;
  final Curve curve;

  @override
  State<TolyTreeAnimatedRows<T>> createState() =>
      _TolyTreeAnimatedRowsState<T>();
}

class _TolyTreeAnimatedRowsState<T> extends State<TolyTreeAnimatedRows<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation =
      AnimationController(vsync: this, duration: widget.duration, value: 1)
        ..addStatusListener(_animationStatus);
  late List<TolyTreeVisibleNode<T>> _rows = List.of(widget.rows);
  Map<String, double> _from = {};
  Set<String> _targets = {};
  Map<String, int> _indices = {};

  @override
  void initState() {
    super.initState();
    _targets =
        widget.rows.map((TolyTreeVisibleNode<T> row) => row.node.id).toSet();
  }

  double _factor(String id) => _factorAt(id, _animation.value);

  double _factorAt(String id, double progress) {
    final double start = _from[id] ?? 1;
    final double end = _targets.contains(id) ? 1 : 0;
    return start + (end - start) * widget.curve.transform(progress);
  }

  @override
  void didUpdateWidget(TolyTreeAnimatedRows<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final List<String> desired =
        widget.rows.map((TolyTreeVisibleNode<T> row) => row.node.id).toList();
    final Map<String, TolyTreeVisibleNode<T>> fresh = {
      for (final TolyTreeVisibleNode<T> row in widget.rows) row.node.id: row
    };
    final List<String> previous = _rows
        .where((TolyTreeVisibleNode<T> row) => _targets.contains(row.node.id))
        .map((TolyTreeVisibleNode<T> row) => row.node.id)
        .toList();
    final bool changed = desired.join('\u0000') != previous.join('\u0000');
    if (!changed) {
      _rows = _rows
          .map((TolyTreeVisibleNode<T> row) => fresh[row.node.id] ?? row)
          .toList();
      return;
    }
    // 拖动重排即时采用新顺序，仅展开或收起引起的增减播放动画。
    final List<String> retained = previous.where(fresh.containsKey).toList();
    final Set<String> previousIds = previous.toSet();
    final List<String> reordered = desired.where(previousIds.contains).toList();
    if (widget.duration == Duration.zero ||
        retained.join('\u0000') != reordered.join('\u0000')) {
      _animation.stop();
      _rows = List.of(widget.rows);
      _targets = fresh.keys.toSet();
      _from = {};
      _animation.value = 1;
      return;
    }
    final Map<String, double> factors = {
      for (final TolyTreeVisibleNode<T> row in _rows)
        row.node.id: _factor(row.node.id)
    };
    _rows = _rows
        .map((TolyTreeVisibleNode<T> row) => fresh[row.node.id] ?? row)
        .toList();
    // 线性合并新行，避免一次展开大量媒体时逐个搜索和插入列表。
    final Set<String> existingIds =
        _rows.map((TolyTreeVisibleNode<T> row) => row.node.id).toSet();
    final Map<String, List<TolyTreeVisibleNode<T>>> insertBefore = {};
    List<TolyTreeVisibleNode<T>> pending = [];
    for (final TolyTreeVisibleNode<T> row in widget.rows) {
      if (existingIds.contains(row.node.id)) {
        insertBefore[row.node.id] = pending;
        pending = [];
      } else {
        pending.add(row);
      }
    }
    _rows = [
      for (final TolyTreeVisibleNode<T> row in _rows) ...[
        ...?insertBefore[row.node.id],
        row,
      ],
      ...pending,
    ];
    _from = {
      for (final TolyTreeVisibleNode<T> row in _rows)
        row.node.id: factors[row.node.id] ?? 0
    };
    _targets = fresh.keys.toSet();
    _animation.duration = widget.duration;
    _animation.forward(from: 0);
  }

  void _animationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() {
      _rows.removeWhere(
          (TolyTreeVisibleNode<T> row) => !_targets.contains(row.node.id));
      _from = {};
    });
  }

  double _fullExtent(TolyTreeVisibleNode<T> row) =>
      widget.rowExtent?.call(row.node, row.depth) ?? widget.itemExtent;

  int? _indexForKey(Key key) =>
      key is ValueKey<String> ? _indices[key.value] : null;

  Widget _buildRow(BuildContext context, int index) {
    final TolyTreeVisibleNode<T> row = _rows[index];
    final double factor = _factor(row.node.id);
    final Widget child = widget.itemBuilder(context, row);
    return KeyedSubtree(
      key: ValueKey<String>(row.node.id),
      child: IgnorePointer(
        ignoring: !_targets.contains(row.node.id),
        child: ExcludeSemantics(
          excluding: !_targets.contains(row.node.id),
          child: ClipRect(
              child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: _fullExtent(row),
                  maxHeight: _fullExtent(row),
                  child: Opacity(opacity: factor.clamp(0, 1), child: child))),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, Widget? child) {
    _indices = {for (int i = 0; i < _rows.length; i++) _rows[i].node.id: i};
    // 每帧提供新的尺寸回调，使虚拟列表重新计算变化中的行高。
    final double progress = _animation.value;
    double extent(int index, SliverLayoutDimensions dimensions) =>
        _fullExtent(_rows[index]) * _factorAt(_rows[index].node.id, progress);
    return ListView.builder(
        controller: widget.controller,
        padding: widget.padding,
        itemCount: _rows.length,
        itemExtentBuilder: extent,
        findChildIndexCallback: _indexForKey,
        itemBuilder: _buildRow);
  }

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: _animation, builder: _buildList);

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
