# 树与复选框能力归并 v1

2026-11-03。以两边完整文件差异为依据，将 CatPic 积累的纯 Flutter 通用扩展回迁 TolyUI。按钮和菜单两边源码、测试完全一致，已由 TolyUI 统一维护；本次不复制产品模型与服务。

## 合并边界

树保留 TolyUI 原有源码与上游测试，只合入有差异的 V2 文件和新导航、行样式、编辑、菜单模块及对应测试。原有 V1 及未变文件不覆盖。新增菜单依赖为纯 Flutter `tolyui_menu`，不引入平台插件；聚合包的依赖和导出配置不变。

复选框仅增加可选 activeColor 参数，默认 Colors.blue；选中、半选、悬浮边框复用此颜色，禁用和回调行为不变。

新能力通过源码联调，版本号暂不调整，也不触发发布。树使用 MediaQuery 减少动画、可变行高虚拟列表和 Color.withValues，Flutter 最低版本声明为 3.27。CatPic、CatCut 负责业务模型、文案注入和持久化。

## 实际文件变更树

```text
modules/
├── data/tolyui_tree/
│   ├── lib/
│   │   ├── toly_tree.dart
│   │   ├── toly_tree_menu.dart
│   │   └── src/
│   │       ├── v2/                 # 行高、动画、拖拽、树行样式及导出
│   │       ├── editing/            # 编辑会话、名称输入、右键菜单
│   │       └── navigation/         # 分组导航、搜索与指示动画
│   ├── test/                       # 保留上游用例，新增迁入的回归
│   ├── pubspec.yaml
│   ├── CHANGELOG.md
│   └── README.md
└── form/tolyui_check_box/
    ├── lib/src/tolyui_check_box.dart
    ├── test/toly_check_box_test.dart
    └── CHANGELOG.md
docs/features/data/tree-merge/v1/desgin.md
```

## 验证结果

TolyUI 树组件 14 项、复选框 3 项、聚合包 2 项测试通过，相关包及聚合入口静态分析通过。产品接入验证覆盖 CatPic 重命名/展开动画 6 项、笔记工作台 1 项和 CatCut 元素树工作台 1 项；CatCut 截图夹具按既有条件跳过，不进行界面截图或导出。
