import 'package:flutter/material.dart';

/// 每一课共用的页面外壳。
///
/// 把"重复的骨架"抽出来复用，是 Flutter 里最常见的代码组织方式。
class LessonScaffold extends StatelessWidget {
  const LessonScaffold({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
    this.floatingActionButton,
  });

  /// 顶部 AppBar 的标题
  final String title;

  /// 进页面第一眼看到的"本课要点"，用不同颜色突出
  final String intro;

  /// 正文内容，会从上到下依次排列
  final List<Widget> children;

  /// 右下角的悬浮按钮（可选），第 8 课的待办清单会用到
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: floatingActionButton,
      // ListView 天生可以滚动，内容再多也不会"溢出"报错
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
              // height 是行高倍数，中文长段落用 1.6 会舒服很多
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }
}

/// 小节标题，统一字号和间距
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// 知识点提示卡片，用来在示例旁边写"人话解释"
class NoteBox extends StatelessWidget {
  const NoteBox(this.text, {super.key, this.icon = Icons.lightbulb_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
