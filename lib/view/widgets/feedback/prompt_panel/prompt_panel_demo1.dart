import 'package:flutter/material.dart';
import 'package:toly_ui/view/widgets/display_nodes/display_nodes.dart';
import 'package:tolyui/tolyui.dart';

@DisplayNode(
  title: '通知权限提示',
  desc: '图标和标题同行，说明下方展示主次操作。面板可直接嵌入页面。',
)
class PromptPanelDemo1 extends StatelessWidget {
  const PromptPanelDemo1({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TolyPromptPanel(
          title: '开启消息通知',
          description: '切到后台后，仍能及时收到新消息。\n通知可随时在系统设置里关闭。',
          icon: const Icon(Icons.notifications_none_rounded),
          primaryAction: TolyPromptAction(
            label: '开启通知',
            onPressed: () => _report(context, '点击了开启通知'),
          ),
          secondaryAction: TolyPromptAction(
            label: '暂不开启',
            onPressed: () => _report(context, '点击了暂不开启'),
          ),
          style: const TolyPromptPanelStyle(accentColor: Color(0xFF275FC4)),
        ),
      );

  void _report(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
