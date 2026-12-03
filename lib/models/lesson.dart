import 'package:flutter/widgets.dart';

/// 首页课程目录项的数据模型（不可变值对象）。
///
/// 【Java 视角对照】：
/// 1. 不可变性：所有字段声明为 `final` 且构造函数带 `const`，等价于 Java 16+ 的 `record Lesson(...)`。
/// 2. 命名参数：构造函数使用 `{required this.code, ...}`，调用处按参数名传值且编译期强制非空，
///    天然替代了 Java 中常见的 Lombok `@Builder` 模式。
/// 3. 依赖隔离：本类仅依赖底层的 `package:flutter/widgets.dart`（获取 [IconData] 与 [WidgetBuilder]），
///    不依赖具体的 Material 或 Cupertino 视觉组件库，保持模型层纯粹。
/// 4. 文档规范：Effective Dart 不使用 Javadoc 的 `@param` / `@return` 标签，而是用 `[标识符]` 在正文中直接引用。
class Lesson {
  /// 创建一个编译期或运行期不可变的 [Lesson] 实例。
  const Lesson({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  /// 课程编号（例如 `'01'`）。
  final String code;

  /// 课程主标题。
  final String title;

  /// 课程核心知识点摘要。
  final String subtitle;

  /// 列表卡片右侧展示的图标数据。
  final IconData icon;

  /// 构建目标课程页面的工厂函数。
  ///
  /// [WidgetBuilder] 本质是函数类型签名 `Widget Function(BuildContext context)`，
  /// 等价于 Java 的函数式接口 `Function<BuildContext, Widget>`：
  /// 首页只保存“如何按需创建页面”的工厂引用，点击跳转时才真正实例化对应页面。
  final WidgetBuilder builder;
}
