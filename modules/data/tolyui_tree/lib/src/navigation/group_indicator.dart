import 'package:flutter/material.dart';

/// 分组展开时显示竖向圆角矩形，折叠时平滑收成圆点，外层点击区尺寸保持不变。
class TolyTreeGroupIndicator extends StatelessWidget {
  const TolyTreeGroupIndicator({required this.expanded, super.key});

  /// 由树节点提供的展开状态，不维护另一份状态。
  final bool expanded;

  @override
  Widget build(BuildContext context) => Center(
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeInOutCubic,
      width: 5,
      height: expanded ? 12 : 5,
      decoration: BoxDecoration(
        color: expanded ? const Color(0xFF4285F4) : const Color(0xFFEA4335),
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
