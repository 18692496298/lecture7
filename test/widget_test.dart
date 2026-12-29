import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_skeleton/data/books.dart';
import 'package:app_skeleton/main.dart';
import 'package:app_skeleton/widgets/book_tile.dart';
import 'package:app_skeleton/widgets/category_tile.dart';

void main() {
  testWidgets('首页渲染分类宫格（GridView.count 三列）', (tester) async {
    await tester.pumpWidget(const AppSkeleton());
    await tester.pumpAndSettle();

    // GridView 懒加载，屏幕内只建可见的几个，这里断言已建出来且数据齐全
    expect(find.byType(CategoryTile), findsWidgets);
    expect(kCategories.length, 8);
    expect(find.text('小说文学'), findsOneWidget);
    expect(find.text('科技科普'), findsOneWidget);
  });

  testWidgets('首页 → 列表 → 详情 三页闭环，详情参数正确', (tester) async {
    await tester.pumpWidget(const AppSkeleton());
    await tester.pumpAndSettle();

    // 首页点分类 → 列表页（去程带货：分类名）
    await tester.tap(find.text('小说文学'));
    await tester.pumpAndSettle();
    expect(find.text('小说文学 · 列表'), findsOneWidget);
    expect(find.text('小说文学·《示例书名 1》'), findsOneWidget);

    // 列表点第一本书 → 详情页（去程带货：强类型 Book）
    await tester.tap(find.byType(BookTile).first);
    await tester.pumpAndSettle();
    expect(find.text('详情页'), findsOneWidget);
    expect(find.text('小说文学·《示例书名 1》'), findsOneWidget);
    expect(find.text('¥18.00'), findsOneWidget);
    expect(find.text('0 次'), findsOneWidget);

    // 详情返回列表
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(find.text('小说文学 · 列表'), findsOneWidget);
  });

  testWidgets('分页模拟：滚到底自动追加 20 条，加载完毕显示"到底啦"', (tester) async {
    await tester.pumpWidget(const AppSkeleton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('小说文学'));
    await tester.pumpAndSettle();

    // 首屏只有 20 条：第 21 条《示例书名 21》尚未构建
    expect(find.text('小说文学·《示例书名 21》'), findsNothing);

    // 反复上拉，触发哨兵项加载；每个分类 25 条，加载完只剩"到底啦"
    bool found = false;
    for (int i = 0; i < 10 && !found; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      found = find.text('到底啦 ✨').evaluate().isNotEmpty;
    }
    expect(found, isTrue, reason: '滚到底应停止加载并显示"到底啦 ✨"');
    expect(find.text('小说文学·《示例书名 25》'), findsOneWidget);
  });

  testWidgets('命名路由表：首页信息按钮进关于页', (tester) async {
    await tester.pumpWidget(const AppSkeleton());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('关于本工程'), findsOneWidget);
    expect(find.text('/about'), findsOneWidget);
  });

  testWidgets('回程带货：列表长按选择后把结果 pop 回首页', (tester) async {
    await tester.pumpWidget(const AppSkeleton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('小说文学'));
    await tester.pumpAndSettle();

    await tester.longPress(find.byType(BookTile).first);
    await tester.pumpAndSettle();
    expect(find.text('仅看高借阅量'), findsOneWidget);

    await tester.tap(find.text('仅看高借阅量'));
    await tester.pumpAndSettle();

    // 回到首页，顶部 banner 展示了 pop 回来的值（证明 await 收到了结果）
    expect(find.text('← 列表页回传：高借阅过滤(小说文学)'), findsOneWidget);
  });
}
