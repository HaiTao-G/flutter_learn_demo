import 'package:flutter/material.dart';

/// 描述"一节课"的数据模型。
///
/// 这本身没什么神奇的，就是用一个普通的 Dart 类来承载数据。
/// 有了它，首页就能用同样的模板渲染出 8 张课程卡片，而不用写 8 遍代码。
class Lesson {
  const Lesson({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  /// 课程序号，例如 "01"
  final String code;

  /// 课程标题
  final String title;

  /// 一句话说明这节课学什么
  final String subtitle;

  /// 卡片左侧的图标
  final IconData icon;

  /// 点击卡片后要打开的页面。
  ///
  /// WidgetBuilder 是一个函数类型：接收 BuildContext，返回 Widget。
  /// MaterialPageRoute 需要的正是这样一个"造页面"的函数，所以直接传进去。
  final WidgetBuilder builder;
}
