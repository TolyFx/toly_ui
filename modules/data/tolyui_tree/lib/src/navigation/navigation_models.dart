import 'package:flutter/widgets.dart';

/// 分组树导航的叶节点，业务仅提供稳定 ID、值与展示内容。
class TolyTreeNavigationItem<T> {
  const TolyTreeNavigationItem({
    required this.id,
    required this.label,
    required this.value,
    required this.icon,
    this.trailing,
  });

  /// 用于树的选择和定位。
  final String id;

  /// 搜索和展示名称。
  final String label;

  /// 点击后交还业务的值。
  final T value;

  /// 紧凑布局也保留的图标。
  final IconData icon;

  /// 可选的业务标识，不参与通用树逻辑。
  final Widget? trailing;
}

/// 父节点只展开或折叠，不交付业务选择值。
class TolyTreeNavigationGroup<T> {
  const TolyTreeNavigationGroup({
    required this.id,
    required this.label,
    required this.items,
    this.description,
    this.showWhenEmpty = false,
  });

  /// 稳定的展开状态标识。
  final String id;

  /// 分组标题。
  final String label;

  /// 业务筛选后的可见子节点。
  final List<TolyTreeNavigationItem<T>> items;

  /// 可选的第二行说明。
  final String? description;

  /// 允许保留尚未放入节点的分组。
  final bool showWhenEmpty;
}
