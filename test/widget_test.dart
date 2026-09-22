// 这是一个 Widget 测试文件。
//
// 测试也是学习 Flutter 的一部分：它能在你不打开模拟器的情况下，
// 快速验证"界面该显示的东西有没有显示出来"。
// 运行方式：flutter test
//
// 常用 API：
//   pumpWidget()      把 App 挂载到测试环境里
//   find.text('xx')   按文字查找组件
//   tester.tap()      模拟点击
//   pumpAndSettle()   等所有动画结束

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_learn_demo/main.dart';

void main() {
  testWidgets('首页应该显示标题和课程卡片', (WidgetTester tester) async {
    await tester.pumpWidget(const LearnApp());

    // 标题栏
    expect(find.text('Flutter 入门 8 课'), findsOneWidget);
    // 第一课的卡片
    expect(find.text('认识 Widget'), findsOneWidget);
  });

  testWidgets('点击课程卡片可以进入对应页面', (WidgetTester tester) async {
    await tester.pumpWidget(const LearnApp());

    await tester.tap(find.text('认识 Widget'));
    // 等页面切换动画播完
    await tester.pumpAndSettle();

    // 第 1 课页面的 AppBar 标题
    expect(find.text('01 认识 Widget'), findsOneWidget);
  });

  testWidgets('课程目录里一共有 8 节课', (WidgetTester tester) async {
    // 直接检查数据源，比在界面上数卡片更可靠（卡片可能没渲染到屏幕外）
    expect(kLessons.length, 8);
    expect(kLessons.first.code, '01');
    expect(kLessons.last.code, '08');
  });
}
