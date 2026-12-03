// Flutter 组件级无头测试（Widget Test）。
//
// 【Java 视角对照】：
// WidgetTest 介于纯单元测试（JUnit）与真机端到端测试（Appium / Espresso）之间，
// 非常类似 Spring Boot 的 `@WebMvcTest` + `MockMvc`：
// 无需启动笨重的 Android 模拟器，直接在宿主机器内存沙箱中渲染组件树、模拟点击与滑动，毫秒级完成断言！
//
// 核心测试原语：
// - `tester.pumpWidget(...)`：挂载根组件并渲染首帧（类似发起请求）；
// - `find.text(...)` / `find.byIcon(...)`：组件树节点查找器（Finder）；
// - `tester.tap(...)` / `tester.enterText(...)`：派发交互事件；
// - `tester.pump()`：手动推进一帧（注意：测试环境中时钟是虚拟静止的，不调用 pump 界面不会重绘）；
// - `tester.pumpAndSettle()`：持续推进虚拟时钟直至所有路由过渡动画结束。

import 'package:flutter_learn_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('首页应正确渲染标题与首节课程入口卡片', (WidgetTester tester) async {
    await tester.pumpWidget(const LearnApp());

    expect(find.text('Flutter 入门 8 课'), findsOneWidget);
    expect(find.text('认识 Widget'), findsOneWidget);
  });

  testWidgets('点击课程卡片应压栈跳转至对应课程页面', (WidgetTester tester) async {
    await tester.pumpWidget(const LearnApp());

    await tester.tap(find.text('认识 Widget'));
    // 等待 MaterialPageRoute 页面切入过渡动画彻底执行完毕。
    await tester.pumpAndSettle();

    expect(find.text('01 认识 Widget'), findsOneWidget);
  });

  test('课程注册表应包含完整的 8 节只读课程配置', () {
    // 纯数据逻辑断言可直接使用轻量 `test(...)`（等价于普通 JUnit `@Test`），无需初始化 WidgetTester。
    expect(kLessons.length, 8);
    expect(kLessons.first.code, '01');
    expect(kLessons.last.code, '08');
  });
}
