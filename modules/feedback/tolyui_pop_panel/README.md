# TolyUI Pop Panel

统一的 Flutter 底部弹出面板模板，提供拖拽条、标题栏、关闭按钮、有限高度内容区与可选底部操作区。

```dart
await TolyPopPanel.show<void>(
  context: context,
  title: '元素配置',
  child: const PropertyForm(),
);
```

确认类交互使用独立的统一面板：

```dart
final bool accepted = await TolyConfirmPanel.show(
  context: context,
  title: '隐私协议',
  message: '请先阅读并同意用户协议和隐私政策',
  cancelLabel: '取消',
  confirmLabel: '同意并继续',
);
```

## 通用提示视图

`TolyPromptPanel` 可以直接放进页面、弹窗或浮层。图标、说明、次按钮和复选项均可省略。组件只负责渲染并回调；勾选状态和「下次不再提醒」的保存规则由宿主负责。

```dart
TolyPromptPanel(
  icon: const Icon(Icons.lock_outline),
  title: '设置登录密码',
  description: '设置后，下次登录可以使用密码。',
  option: TolyPromptOption(
    label: '下次不再提醒',
    checked: checked,
    onChanged: updateChecked,
  ),
  secondaryAction: TolyPromptAction(
    label: '稍后设置',
    onPressed: deferSetup,
  ),
  primaryAction: TolyPromptAction(
    label: '设置密码',
    onPressed: openPasswordSetup,
  ),
)
```

可以通过 `TolyPromptPanelStyle` 设置强调色、说明字号、纵向间距和最大宽度。通过 `package:tolyui/tolyui.dart` 或 `package:tolyui_pop_panel/tolyui_pop_panel.dart` 导入。
