import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolyui_tree/toly_tree.dart';

void main() {
  testWidgets('通用节点行的上下留白可点击，外边距不显示手形指针', (WidgetTester tester) async {
    int selections = 0;
    Widget buildItem(
      BuildContext context,
      TolyTreeItemDetails<String> details,
    ) =>
        TolyTreeItem<String>(details: details, label: details.node.data);
    await tester.pumpWidget(
      _app(
        TolyTreeV2<String>(
          nodes: [TreeNode<String>(id: 'leaf', data: '节点', isLeaf: true)],
          nodeBuilder: _label,
          itemBuilder: buildItem,
          itemExtent: 36,
          onSelectedIdsChanged: (Set<String> ids) => selections++,
        ),
      ),
    );
    final Rect row = tester.getRect(find.byType(AnimatedContainer));
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );
    await mouse.addPointer(location: const Offset(400, 400));
    for (final Offset position in [
      row.topLeft + const Offset(50, 2),
      row.bottomLeft + const Offset(50, -2),
      row.centerRight - const Offset(2, 0),
      row.centerLeft + const Offset(2, 0),
    ]) {
      await mouse.moveTo(position);
      await tester.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await mouse.down(position);
      await mouse.up();
      await tester.pumpAndSettle();
    }
    expect(selections, 4);
    await mouse.moveTo(row.centerRight + const Offset(4, 0));
    await tester.pumpAndSettle();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
    await mouse.removePointer();
  });

  testWidgets('展开入口与选择隔离，隐藏操作不占点击，键盘使用同一树状态', (WidgetTester tester) async {
    int selections = 0;
    int actions = 0;
    Widget buildItem(
      BuildContext context,
      TolyTreeItemDetails<String> details,
    ) =>
        TolyTreeItem<String>(
          details: details,
          label: details.node.data,
          trailing: const Text('3'),
          actions: GestureDetector(
            onTap: () => actions++,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(width: 28, child: Center(child: Text('操作'))),
          ),
        );
    await tester.pumpWidget(
      _app(
        TolyTreeV2<String>(
          nodes: [
            TreeNode<String>(
              id: 'parent',
              data: '父节点',
              children: [
                TreeNode<String>(id: 'child', data: '子节点', isLeaf: true),
              ],
            ),
          ],
          nodeBuilder: _label,
          itemBuilder: buildItem,
          itemExtent: 36,
          expandOnNodeTap: false,
          onSelectedIdsChanged: (Set<String> ids) => selections++,
        ),
      ),
    );
    expect(find.text('操作').hitTestable(), findsNothing);
    final Rect initialRow = tester.getRect(find.byType(AnimatedContainer));
    expect(initialRow.right - tester.getRect(find.text('3')).right, 8);
    await tester.tap(find.byIcon(Icons.keyboard_arrow_right_rounded));
    await tester.pumpAndSettle();
    expect(find.text('子节点'), findsOneWidget);
    expect(selections, 0);
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: const Offset(400, 400));
    final Offset original = tester.getTopLeft(find.text('父节点'));
    await mouse.moveTo(tester.getCenter(find.text('父节点')));
    await tester.pumpAndSettle();
    expect(find.text('操作').hitTestable(), findsOneWidget);
    expect(
        tester.getRect(find.byType(AnimatedContainer).first).right -
            tester.getRect(find.text('3').first).right,
        28);
    expect(tester.getTopLeft(find.text('父节点')), original);
    await tester.tap(find.text('操作').first);
    await tester.pumpAndSettle();
    expect(actions, 1);
    expect(selections, 0);
    await mouse.moveTo(const Offset(400, 400));
    await tester.pumpAndSettle();
    final Rect parent = tester.getRect(find.byType(AnimatedContainer).first);
    await tester.tapAt(parent.centerRight - const Offset(12, 0));
    await tester.pumpAndSettle();
    expect(actions, 1);
    expect(selections, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(selections, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('子节点'), findsNothing);
    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('通用节点行复用拖放规则，禁止拖动节点不成为拖拽源', (WidgetTester tester) async {
    TolyTreeDropResult<String>? dropped;
    Widget buildItem(
      BuildContext context,
      TolyTreeItemDetails<String> details,
    ) =>
        TolyTreeItem<String>(details: details, label: details.node.data);
    await tester.pumpWidget(
      _app(
        TolyTreeV2<String>(
          nodes: [
            TreeNode<String>(id: 'fixed', data: '固定节点', isLeaf: true),
            TreeNode<String>(id: 'source', data: '来源', isLeaf: false),
            TreeNode<String>(id: 'target', data: '目标', isLeaf: false),
          ],
          nodeBuilder: _label,
          itemBuilder: buildItem,
          itemExtent: 36,
          draggable: true,
          canDrag: (TreeNode<String> node) => node.id != 'fixed',
          canDrop: _canDrop,
          onDrop: (TolyTreeDropResult<String> result) => dropped = result,
        ),
      ),
    );
    expect(find.byType(Draggable<TreeNode<String>>), findsNWidgets(2));
    final TestGesture drag = await tester.startGesture(
      tester.getCenter(find.text('来源')),
    );
    await drag.moveBy(const Offset(40, 0));
    await tester.pump();
    final Finder preview = find.text('来源').last;
    final TextStyle previewStyle =
        DefaultTextStyle.of(tester.element(preview)).style;
    expect(previewStyle.fontSize, 12);
    expect(previewStyle.decoration, TextDecoration.none);
    expect(previewStyle.color, isNot(const Color(0xFFD32F2F)));
    final Finder feedback =
        find.ancestor(of: preview, matching: find.byType(DecoratedBox)).first;
    expect(tester.getSize(feedback).height, lessThan(40));
    await drag.moveTo(tester.getCenter(find.text('目标')));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(dropped?.source.id, 'source');
    expect(dropped?.target?.id, 'target');
    expect(dropped?.position, TolyTreeDropPosition.inside);
    await tester.tap(find.text('来源'));
    await tester.pumpAndSettle();
    final Finder sourceRow =
        find.byKey(const ValueKey<String>('toly_tree_v2_source'));
    expect(
        find.descendant(
            of: sourceRow,
            matching: find.byIcon(Icons.keyboard_arrow_down_rounded)),
        findsOneWidget);
    await tester.tap(find.text('来源'));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: sourceRow,
            matching: find.byIcon(Icons.keyboard_arrow_right_rounded)),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget tree) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 218, height: 400, child: tree),
        ),
      ),
    );

Widget _label(TreeNode<String> node) => Text(node.data);

bool _canDrop(
  TreeNode<String> source,
  TreeNode<String>? target,
  TolyTreeDropPosition position,
) =>
    target?.id == 'target' && source.id == 'source';
