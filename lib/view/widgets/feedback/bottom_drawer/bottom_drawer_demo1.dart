import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:toly_ui/view/widgets/display_nodes/display_nodes.dart';
import 'package:tolyui/tolyui.dart';

@DisplayNode(
  title: '顶部拖拽与正文滚动',
  desc: '抽屉以可用高度的 70% 打开，拖动顶部可展开到 85% 或向下关闭。正文支持滚轮和拖动滚动。',
)
class BottomDrawerDemo1 extends StatelessWidget {
  const BottomDrawerDemo1({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton(
          onPressed: () => _openDrawer(context),
          style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
          child: const Text('打开底部抽屉'),
        ),
      );

  Future<void> _openDrawer(BuildContext context) async {
    await showTolyBottomDrawer<void>(
      context: context,
      useRootNavigator: true,
      builder: _buildDrawer,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final ScrollBehavior scrollBehavior = ScrollConfiguration.of(context);
    return TolyBottomDrawer(
      header: _buildHeader(context),
      child: ScrollConfiguration(
        behavior: scrollBehavior.copyWith(
          dragDevices: {...scrollBehavior.dragDevices, PointerDeviceKind.mouse},
        ),
        child: ListView.separated(
          primary: false,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: 24,
          separatorBuilder: _buildSeparator,
          itemBuilder: _buildRecord,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '处理记录',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: '关闭',
                  onPressed: Navigator.of(context).pop,
                  style:
                      const ButtonStyle(splashFactory: NoSplash.splashFactory),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      );

  Widget _buildSeparator(BuildContext context, int index) =>
      const Divider(height: 1);

  Widget _buildRecord(BuildContext context, int index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text('第 ${index + 1} 条记录'),
      );
}
