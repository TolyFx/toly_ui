# TolyTree V2

`TolyTreeV2` 保留 V1 的 `TreeNode<T>`，并兼容 `nodes`、`nodeBuilder`、
`onTap`、`onExpand`、`loadData`、`indent` 与图标等主要入口。

V2 始终将展开路径扁平化后交给 `ListView.builder`，同时提供：

- 外部受控的 `expandedIds` 和 `selectedIds`；
- 单选、多选和不可选模式；
- 无 `InkWell`、无水波纹的默认桌面交互；
- 完整的 `itemBuilder` 节点行构建能力；
- 上下选择、左右展开、Enter、Space、F2 和 Delete；
- 兼容 `TreeNode.isExpanded`、`TreeNode.isSelected` 的非受控模式。

```dart
TolyTreeV2<FileItem>(
  nodes: nodes,
  nodeBuilder: buildFileContent,
  expandedIds: expandedIds,
  selectedIds: selectedIds,
  onExpandedIdsChanged: updateExpandedIds,
  onSelectedIdsChanged: updateSelectedIds,
  itemBuilder: buildDesktopFileRow,
)
```

`itemBuilder` 会收到 `TolyTreeItemDetails<T>`，业务可以完全控制一行的图标、
背景、复选框、尾部操作和右键区域，同时调用其中的标准展开与选择操作。

## 通用节点行

一般目录树使用 `TolyTreeItem<T>`，无需在应用中重复实现背景、缩进和点击区域：

```dart
Widget buildItem(BuildContext context, TolyTreeItemDetails<FileItem> details) {
  return TolyTreeItem<FileItem>(
    details: details,
    label: details.node.data.name,
    leading: const Icon(Icons.folder_outlined),
    trailing: Text('${details.node.data.count}'),
    actions: buildFileMenu(details.node),
    style: const TolyTreeItemStyle(indent: 12),
  );
}
```

- `leading`：图标槽位，默认继承节点行图标主题。
- `labelWidget`：自定义名称槽位，例如原位编辑框；编辑时可用 `interactionEnabled: false` 关闭行选择与双击，输入框独立接收事件。
- `trailing`：常驻数量或状态，默认继承尾部文字样式。
- `actions`：仅悬浮展示，隐藏时不占宽度、不接收点击；尾部数量自然靠右。
- `onDoubleClick`：300 毫秒内相距不超过 18px 的连续点击执行此操作，第二击不重复单击。首击立即执行 `details.onTap`，不使用 Flutter 的双击手势识别器。业务操作按钮与展开箭头保持独立响应。
- `style`：统一配置间距、颜色、文字和悬浮动画；层级缩进应与树的 `indent` 对齐。
- 节点行接受固定行高约束，适用于 `TolyTreeV2.itemBuilder`。
- 整个背景区域可点击，展开与操作按钮单独响应，外边距不显示点击指针。
- 激活节点的标题、图标、尾部数量与展开箭头统一使用主题色。
- `isLeaf: true` 不显示展开控件；非叶节点可以保留目录展开入口。
- 系统开启减少动画时关闭颜色过渡；普通悬浮不使用水波纹或阴影。
- 默认拖拽预览显式设置 12px 文字样式与边距，避免进入 Overlay 后出现红字黄线的调试样式。

数据构造、节点计数、菜单内容和持久化仍由调用方负责。不要同时通过 `onTap`
和 `onSelectedIdsChanged` 执行同一份查询或持久化操作，以免一次点击重复通知业务。

组件测试可使用 CatPic 已解析的依赖运行：

```sh
cd client
flutter test ../packages/tolyui_tree/test/tree_item_test.dart
```

## 可复用编辑交互

由 `TolyTreeEditController<T>` 持有单一编辑会话，页面使用自己的业务类型作为 `T`：

- `beginRename(id:, value:, initialName:)`：双击、F2 和菜单共用入口。
- `beginCreate(id:, value:, initialName:, parentId:)`：传入临时节点，页面按会话 `isNew` 将其插入对应位置；ID 由页面生成，不能与持久节点重复。
- `TolyTreeEditField<T>`：放入节点行的 `labelWidget`，`onSave(session, name)` 中执行保存。创建时即使保留默认名称也提交；修改时不变名称直接结束。
- 页面监听控制器刷新树，编辑行设置 `interactionEnabled: false`。取消/完成后从 `session` 移除临时展示，不自行保留第二份编辑状态。
- 异步保存失败保留会话和输入；保存期间禁止切换会话及取消。旧编辑器销毁回调按会话实例校验，不能结束后续同 ID 编辑。
- `TolyTreeNameEditor` 可独立使用，并配置名称长度、文本样式及空名称提示。
- `TolyTreeV2(controller: scrollController)` 可直接维护滚动状态，控制器由页面创建和释放。

这些接口不定义目录、媒体或记录数据结构。删除确认、业务菜单、权限、持久化和错误提示策略仍由页面决定。
