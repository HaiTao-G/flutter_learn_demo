import 'package:material_ui/material_ui.dart';

/// 所有课程页面的通用骨架容器。
///
/// 【Java 视角对照 —— 组合优于继承（Composition over Inheritance）】：
/// 在传统面向对象框架中，复用页面骨架可能会定义一个 `abstract class BaseLessonPage` 并重写模板方法；
/// 而在 Flutter 中，**绝不通过继承 Widget 来复用 UI 结构**，而是封装一个接收 [children] 插槽的容器组件，
/// 各课程页面在 `build()` 中直接返回 `LessonScaffold(...)` 即可。
class LessonScaffold extends StatelessWidget {
  /// 创建一个包含顶部导航栏、导读卡片与可滚动正文的 [LessonScaffold]。
  const LessonScaffold({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
    this.floatingActionButton,
  });

  /// 顶部 [AppBar] 显示的页面标题。
  final String title;

  /// 页面顶部高亮卡片中的本课导读说明。
  final String intro;

  /// 按垂直顺序排列在导读卡片下方的正文组件列表。
  final List<Widget> children;

  /// 页面右下角的可选悬浮操作按钮（例如第 8 课的新增任务按钮）。
  ///
  /// 类型后缀 `?` 表示可空类型（Nullable），等价于 Java 中显式声明的 `@Nullable Widget` 或 `Optional<Widget>`，
  /// Dart 在编译期强制空安全检查，杜绝未判空的 `NullPointerException`。
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: floatingActionButton,
      // ListView 默认提供垂直滚动视口（Viewport），避免课程内容超出屏幕高度时触发溢出异常。
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 48),
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              intro,
              // height 为行高倍数（line-height），中文段落设为 1.6 阅读体验更佳。
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 4),
          // 展开运算符 `...`（Spread Operator）：将 children 列表中的元素平铺注入当前父列表。
          ...children,
        ],
      ),
    );
  }
}

/// 课程内的小节标题组件，统一控制上下间距与字重。
class SectionTitle extends StatelessWidget {
  /// 创建一个显示 [text] 的小节标题。
  const SectionTitle(this.text, {super.key});

  /// 小节标题文本（此处使用位置参数而非命名参数，调用更简洁：`SectionTitle('1. xxx')`）。
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// 课程内的知识点总结与练习提示卡片。
class NoteBox extends StatelessWidget {
  /// 创建一个带图标的提示卡片，[icon] 默认为灯泡图标。
  const NoteBox(this.text, {super.key, this.icon = Icons.lightbulb_outline});

  /// 提示正文内容。
  final String text;

  /// 左侧展示的提示图标。
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          // Row 内部如果有长文本，必须套一层 Expanded 赋予宽度上限约束，否则文本不换行会横向溢出。
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
