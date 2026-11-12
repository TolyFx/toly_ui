import 'package:flutter/material.dart';

import '../toly_tree.dart';
import '../v2/v2.dart';
import 'navigation_models.dart';
import 'group_indicator.dart';

/// 共用媒体库树节点行的分组导航，搜索和展开只影响展示。
class TolyTreeNavigation<T> extends StatefulWidget {
  const TolyTreeNavigation({
    required this.selectedId,
    required this.groups,
    required this.onSelected,
    this.width = 168,
    this.searchFieldKey,
    this.searchHint = '搜索工具',
    this.clearSearchLabel = '清空搜索',
    this.noMatchesLabel = '没有匹配的工具',
    super.key,
  });

  /// 当前激活的工具。
  final String selectedId;

  /// 图片、视频等业务提供各自的分组和节点。
  final List<TolyTreeNavigationGroup<T>> groups;

  /// 业务可保留原有搜索框定位键。
  final Key? searchFieldKey;

  /// 搜索占位由宿主按当前语言提供。
  final String searchHint;

  /// 清空搜索的无障碍名称由宿主提供。
  final String clearSearchLabel;

  /// 搜索结果为空时由宿主提供提示。
  final String noMatchesLabel;

  /// 叶节点选择交给工作台切换独立会话。
  final ValueChanged<T> onSelected;

  /// 窄窗口退为图标导航，保留主画布空间。
  final double width;

  @override
  State<TolyTreeNavigation<T>> createState() => _TolyTreeNavigationState<T>();
}

class _TolyTreeNavigationState<T> extends State<TolyTreeNavigation<T>> {
  /// 搜索只筛选导航，不影响来源或处理状态。
  final TextEditingController _search = TextEditingController();

  /// 默认展开全部父节点，清空搜索后恢复用户的展开选择。
  late Set<String> _expanded = {
    for (final TolyTreeNavigationGroup<T> group in widget.groups) group.id,
  };

  /// 当前匹配关键词。
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool compact = widget.width < 100;
    final List<TreeNode<_NavigationNode<T>>> nodes = _nodes(compact);
    return Container(
      width: widget.width,
      decoration: const BoxDecoration(
        color: Color(0xFFFAFBFC),
        border: Border(right: BorderSide(color: Color(0xFFE8EBEF))),
      ),
      child: Column(
        children: [
          if (!compact) _searchField() else const SizedBox(height: 12),
          Expanded(
            child: nodes.isEmpty
                ? Center(
                    child: Text(
                      widget.noMatchesLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF929AA5)),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: TolyTreeV2<_NavigationNode<T>>(
                      nodes: nodes,
                      nodeBuilder: _label,
                      itemBuilder: _item,
                      itemExtent: 32,
                      rowExtent: _rowExtent,
                      indent: 12,
                      selectedIds: {widget.selectedId},
                      expandedIds: _query.isEmpty
                          ? _expanded
                          : {
                              for (final TreeNode<_NavigationNode<T>> node
                                  in nodes)
                                node.id,
                            },
                      onExpandedIdsChanged: _expand,
                      onTap: _select,
                      expandOnNodeTap: false,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// 搜索栏与首页保持白底、细边框和紧凑图标，不增加标题。
  Widget _searchField() => Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: const Color(0xFFE5E8ED)),
          ),
          child: TextField(
            key: widget.searchFieldKey,
            controller: _search,
            onChanged: _filter,
            style: const TextStyle(fontSize: 12, color: Color(0xFF414A55)),
            decoration: InputDecoration(
              hintText: widget.searchHint,
              hintStyle:
                  const TextStyle(fontSize: 12, color: Color(0xFF9AA1AB)),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              prefixIconConstraints: const BoxConstraints.tightFor(
                width: 28,
                height: 32,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 15,
                color: Color(0xFF929AA5),
              ),
              suffixIconConstraints: const BoxConstraints.tightFor(
                width: 24,
                height: 32,
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : Tooltip(
                      message: widget.clearSearchLabel,
                      child: GestureDetector(
                        onTap: _clear,
                        behavior: HitTestBehavior.opaque,
                        child: const Icon(
                          Icons.close,
                          size: 12,
                          color: Color(0xFF929AA5),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      );

  void _filter(String value) =>
      setState(() => _query = value.trim().toLowerCase());
  void _clear() {
    _search.clear();
    _filter('');
  }

  void _expand(Set<String> ids) {
    if (_query.isEmpty) setState(() => _expanded = ids);
  }

  void _select(TreeNode<_NavigationNode<T>> node) {
    final TolyTreeNavigationItem<T>? item = node.data.item;
    if (item != null) widget.onSelected(item.value);
  }

  /// 匹配父节点时保留全部子工具，匹配叶节点时保留它的父节点。
  List<TreeNode<_NavigationNode<T>>> _nodes(bool compact) {
    final List<TreeNode<_NavigationNode<T>>> result = [];
    for (final TolyTreeNavigationGroup<T> group in widget.groups) {
      final bool groupMatch = _query.isEmpty ||
          '${group.label} ${group.description ?? ''}'.toLowerCase().contains(
                _query,
              );
      final List<TreeNode<_NavigationNode<T>>> children = [
        for (final TolyTreeNavigationItem<T> item in group.items)
          if (groupMatch || item.label.toLowerCase().contains(_query))
            TreeNode<_NavigationNode<T>>(
              id: item.id,
              data: _NavigationNode<T>(item.label, item: item),
              isLeaf: true,
            ),
      ];
      if (compact) {
        result.addAll(children);
      } else if (children.isNotEmpty || (group.showWhenEmpty && groupMatch)) {
        result.add(
          TreeNode<_NavigationNode<T>>(
            id: group.id,
            data: _NavigationNode<T>(
              group.label,
              description: group.description,
              count: children.length,
            ),
            children: children,
            selectable: false,
            isLeaf: false,
          ),
        );
      }
    }
    return result;
  }

  /// 子节点上下各收紧1px，父级标题保持32px。
  double _rowExtent(TreeNode<_NavigationNode<T>> node, int depth) =>
      node.data.item == null ? 32 : 30;

  Widget _label(TreeNode<_NavigationNode<T>> node) => Text(node.data.label);

  Widget _item(
    BuildContext context,
    TolyTreeItemDetails<_NavigationNode<T>> details,
  ) {
    final _NavigationNode<T> node = details.node.data;
    final bool compact = widget.width < 100;
    final Widget? groupLabel = node.item != null
        ? null
        : GestureDetector(
            onTap: details.onToggleExpansion,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        node.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF39434D),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${node.count})',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF929AA5),
                      ),
                    ),
                  ],
                ),
                if (node.description != null)
                  Text(
                    node.description!,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF929AA5),
                    ),
                  ),
              ],
            ),
          );
    return Semantics(
      label: node.label,
      child: TolyTreeItem<_NavigationNode<T>>(
        details: details,
        label: node.label,
        expansionIndicator: node.item == null
            ? TolyTreeGroupIndicator(expanded: details.isExpanded)
            : null,
        labelWidget: compact ? const SizedBox.shrink() : groupLabel,
        leading: node.item == null
            ? null
            : Icon(node.item!.icon, size: compact ? 18 : 15),
        trailing: compact ? null : node.item?.trailing,
        style: TolyTreeItemStyle(
          startPadding: compact ? 6 : 7,
          endPadding: compact ? 4 : 8,
          expandWidth: compact || node.item != null ? 0 : 19,
          indent: 12,
          iconSize: compact ? 18 : 17,
          iconGap: compact ? 3 : 7,
          hoverColor: const Color(0xFFFFF3E6),
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF39434D),
          ),
        ),
      ),
    );
  }
}

/// 行数据只包含展示信息与可选工具，父节点不触发会话切换。
class _NavigationNode<T> {
  const _NavigationNode(
    this.label, {
    this.description,
    this.item,
    this.count = 0,
  });

  /// 行名称。
  final String label;

  /// 当前展示的子工具数，搜索时只统计匹配项。
  final int count;

  /// 父节点说明。
  final String? description;

  /// 叶节点对应工具。
  final TolyTreeNavigationItem<T>? item;
}
