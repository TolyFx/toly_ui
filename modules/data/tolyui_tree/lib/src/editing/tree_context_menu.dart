import 'package:flutter/widgets.dart';
import 'package:tolyui_menu/tolyui_menu.dart';

/// 通用树和工作台共用的鼠标右键菜单锚点。
class TolyTreeContextMenu extends StatefulWidget {
  const TolyTreeContextMenu({
    required this.entries,
    required this.onSelected,
    required this.child,
    super.key,
  });

  /// 根菜单条目，支持 TolyUI 级联菜单。
  final List<TolyMenuEntry> entries;

  /// 用户选择叶子项后转交业务组件处理。
  final ValueChanged<TolyMenuItem> onSelected;

  /// 保留原有左键、长按与拖拽行为的目标区域。
  final Widget child;

  @override
  State<TolyTreeContextMenu> createState() => _TolyTreeContextMenuState();
}

class _TolyTreeContextMenuState extends State<TolyTreeContextMenu> {
  /// 使用 TolyUI 管理浮层、焦点、取消与级联状态。
  final TolyMenuController _controller = TolyMenuController();

  /// 右键位置对应的零尺寸菜单锚点。
  Offset _position = Offset.zero;

  /// 靠近窗口底部时向上展开。
  bool _openAbove = false;

  /// 丢弃已被后续右键或销毁取代的延迟打开请求。
  int _openGeneration = 0;

  @override
  void dispose() {
    _openGeneration++;
    _controller.dispose();
    super.dispose();
  }

  /// 右键手势确认归属后定位并打开，避免父子区域同时响应按下事件。
  void _open(TapUpDetails details) {
    _controller.close();
    final int generation = ++_openGeneration;
    setState(() {
      _position = details.localPosition;
      _openAbove =
          details.globalPosition.dy > MediaQuery.sizeOf(context).height - 260;
    });
    void openAfterLayout(Duration time) {
      if (mounted && generation == _openGeneration) _controller.open();
    }

    WidgetsBinding.instance.addPostFrameCallback(openAfterLayout);
  }

  Widget _anchor(BuildContext context, TolyMenuController controller) =>
      const SizedBox.shrink();

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapUp: _open,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            widget.child,
            Positioned(
              left: _position.dx,
              top: _position.dy,
              child: TolyMenuAnchor(
                controller: _controller,
                placement: _openAbove
                    ? TolyMenuPlacement.topStart
                    : TolyMenuPlacement.bottomStart,
                entries: widget.entries,
                gap: 0,
                toggleOnTap: false,
                builder: _anchor,
                onSelected: widget.onSelected,
              ),
            ),
          ],
        ),
      );
}
