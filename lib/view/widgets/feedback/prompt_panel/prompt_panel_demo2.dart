import 'package:flutter/material.dart';
import 'package:toly_ui/view/widgets/display_nodes/display_nodes.dart';
import 'package:tolyui/tolyui.dart';

@DisplayNode(
  title: '可选复选项',
  desc: '由宿主持有复选框状态。点击稍后设置时，可读取是否勾选了下次不再提醒。',
)
class PromptPanelDemo2 extends StatefulWidget {
  const PromptPanelDemo2({super.key});

  @override
  State<PromptPanelDemo2> createState() => _PromptPanelDemo2State();
}

class _PromptPanelDemo2State extends State<PromptPanelDemo2> {
  /// 是否勾选下次不再提醒。
  bool _checked = false;

  void _updateOption(bool checked) => setState(() => _checked = checked);

  void _defer() => _report(_checked ? '已勾选不再提醒' : '已选择稍后设置');

  void _continue() => _report('点击了设置密码');

  void _report(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TolyPromptPanel(
          title: '设置登录密码',
          description: '设置后，下次登录可以使用密码。\n现在跳过，也可以稍后在设置里添加。',
          icon: const Icon(Icons.lock_outline_rounded),
          option: TolyPromptOption(
            label: '下次不再提醒',
            checked: _checked,
            onChanged: _updateOption,
          ),
          primaryAction: TolyPromptAction(label: '设置密码', onPressed: _continue),
          secondaryAction: TolyPromptAction(label: '稍后设置', onPressed: _defer),
          style: const TolyPromptPanelStyle(accentColor: Color(0xFF275FC4)),
        ),
      );
}
