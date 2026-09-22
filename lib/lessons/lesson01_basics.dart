import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 1 课】认识 Widget
///
/// Flutter 里最核心的一句话：**一切皆 Widget**。
/// 文字、图标、按钮、间距、对齐方式，甚至"整个屏幕"和"应用本身"，全都是 Widget。
/// 你要做的事情，就是把这些 Widget 像搭积木一样拼成一棵树（Widget Tree）。
///
/// 本课的四个基础组件：
/// 1. Text      显示文字
/// 2. Icon      显示图标
/// 3. Button    接收点击
/// 4. Container 带样式的"盒子"，用来包裹其他组件
class Lesson01Basics extends StatelessWidget {
  const Lesson01Basics({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme.of(context) 拿到的是当前主题。
    // 用它来取颜色和字体，App 将来切换深色模式时你的界面会自动跟着变，
    // 这比到处写死 Color(0xFF...) 要明智得多。
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '01 认识 Widget',
      intro: 'Flutter 没有 HTML、没有 CSS，界面就是 Dart 代码。'
          '你在 build() 里返回什么，屏幕上就显示什么。这一课先把最基础的四个组件摸熟。',
      children: [
        const SectionTitle('1. Text —— 显示文字'),
        Text('这是最简单的 Text', style: textTheme.bodyLarge),
        Text(
          '加一个 style 就能改样式',
          style: textTheme.titleLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // 长文本 + 溢出处理：maxLines 限制行数，overflow 决定超出后怎么显示
        const Text(
          '这是一段特别长的文字，用来演示溢出处理。当文字超过两行之后，'
          'maxLines 设为 2、overflow 设为 ellipsis，多余的部分就会被省略号代替。',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SectionTitle('2. Icon —— 内置图标库'),
        // Wrap 是"会自动换行"的布局，屏幕窄了就往下一行排，比 Row 更抗压
        Wrap(
          spacing: 18,
          runSpacing: 14,
          children: <Widget>[
            const Icon(Icons.home, size: 30),
            Icon(Icons.search, size: 30, color: scheme.primary),
            const Icon(Icons.favorite, size: 30, color: Colors.pink),
            const Icon(Icons.settings, size: 30, color: Colors.blueGrey),
            Icon(Icons.star, size: 30, color: Colors.amber.shade700),
            const Icon(Icons.notifications_active, size: 30),
          ],
        ),

        const SectionTitle('3. 按钮 —— 四种常用样式'),
        // 点击按钮时用 SnackBar 给个反馈，这样你能立刻看到"事件"是怎么发生的
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton(
              onPressed: () => _toast(context, 'FilledButton：页面里最重要的操作'),
              child: const Text('FilledButton'),
            ),
            ElevatedButton(
              onPressed: () => _toast(context, 'ElevatedButton：带阴影的主按钮'),
              child: const Text('ElevatedButton'),
            ),
            OutlinedButton(
              onPressed: () => _toast(context, 'OutlinedButton：次要操作'),
              child: const Text('OutlinedButton'),
            ),
            TextButton(
              onPressed: () => _toast(context, 'TextButton：最弱的操作，比如"取消"'),
              child: const Text('TextButton'),
            ),
            IconButton(
              tooltip: '喜欢',
              onPressed: () => _toast(context, 'IconButton：只有一个图标'),
              icon: const Icon(Icons.favorite_border),
            ),
          ],
        ),

        const SectionTitle('4. Container —— 最常用的盒子'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.8),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            'padding 是内边距，decoration 负责背景色 / 圆角 / 边框。',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 盒子可以一层层套：外层负责边框，内层负责背景，互不干扰
        Center(
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.primary),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('盒子里还有盒子'),
            ),
          ),
        ),

        const NoteBox(
          '关键理解：build() 方法是一段"描述"，不是一串"命令"。'
          '你只是告诉 Flutter"现在应该长这样"，至于怎么画、什么时候重画，交给框架。'
          '所以要改变界面，思路是"改数据 + 重建"，而不是"去找到那个控件改它的属性"。',
        ),
        const NoteBox(
          '动手练习：把上面这段长文字的 maxLines 改成 1，看看效果；'
          '再给 Container 加一个 boxShadow 属性做投影。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }

  /// 弹一条短提示。
  ///
  /// ScaffoldMessenger 需要 BuildContext 才能找到当前位置的 Scaffold，
  /// 所以要从 build() 里把 context 传进来。
  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      // 先关掉上一条，连续点击时不会排队卡顿
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }
}
