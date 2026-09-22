import 'package:flutter/material.dart';

import 'lessons/lesson01_basics.dart';
import 'lessons/lesson02_layout.dart';
import 'lessons/lesson03_lists.dart';
import 'lessons/lesson04_state.dart';
import 'lessons/lesson05_forms.dart';
import 'lessons/lesson06_navigation.dart';
import 'lessons/lesson07_async.dart';
import 'lessons/lesson08_todo_app.dart';
import 'models/lesson.dart';

/// 整个 App 的入口。
///
/// 任何 Flutter 程序都是从 main() 开始的，里面只做一件事：runApp(你的根组件)。
void main() {
  runApp(const LearnApp());
}

/// 根组件：在这里配置全局的样式和首页。
class LearnApp extends StatelessWidget {
  const LearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter 入门 Demo',
      // 右上角的 DEBUG 角标，学习时可以留着，正式发布时去掉
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 给一个种子颜色，Flutter 会自动生成整套 Material 3 配色方案。
        // 想换主题色？改这一行就够了。
        colorSchemeSeed: const Color(0xFF4F46E5),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF4F46E5),
        brightness: Brightness.dark,
      ),
      // 跟随系统的深色 / 浅色模式
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

/// 课程目录。
///
/// 首页就是照着这个列表渲染出来的 —— 加一节课只需要在这里加一条数据，
/// 不用去改首页的布局代码。
final List<Lesson> kLessons = <Lesson>[
  Lesson(
    code: '01',
    title: '认识 Widget',
    subtitle: 'Text · Icon · 按钮 · Container，一切皆 Widget',
    icon: Icons.widgets_outlined,
    builder: (BuildContext context) => const Lesson01Basics(),
  ),
  Lesson(
    code: '02',
    title: '布局 Row / Column / Stack',
    subtitle: '横排竖排、空间分配、层叠，以及溢出报错怎么办',
    icon: Icons.dashboard_outlined,
    builder: (BuildContext context) => const Lesson02Layout(),
  ),
  Lesson(
    code: '03',
    title: '列表 ListView',
    subtitle: 'ListView.builder · 下拉刷新 · 滑动删除 · 网格',
    icon: Icons.list_alt_outlined,
    builder: (BuildContext context) => const Lesson03Lists(),
  ),
  Lesson(
    code: '04',
    title: '状态 State 与 setState',
    subtitle: '界面为什么会更新，以及三种状态方案的取舍',
    icon: Icons.refresh_outlined,
    builder: (BuildContext context) => const Lesson04State(),
  ),
  Lesson(
    code: '05',
    title: '表单 Form 与校验',
    subtitle: '输入框 · 开关 · 多选 · 单选 · 滑块 · validator',
    icon: Icons.edit_note_outlined,
    builder: (BuildContext context) => const Lesson05Forms(),
  ),
  Lesson(
    code: '06',
    title: '页面跳转 Navigator',
    subtitle: 'push / pop · 传参 · 返回数据 · 弹窗与底部弹层',
    icon: Icons.swap_horiz_outlined,
    builder: (BuildContext context) => const Lesson06Navigation(),
  ),
  Lesson(
    code: '07',
    title: '异步 Future 与网络',
    subtitle: 'FutureBuilder · 加载/成功/失败三态 · Stream',
    icon: Icons.cloud_download_outlined,
    builder: (BuildContext context) => const Lesson07Async(),
  ),
  Lesson(
    code: '08',
    title: '综合实战：待办清单',
    subtitle: '把前面七课的零件组装成一个能用的 App',
    icon: Icons.task_alt_outlined,
    builder: (BuildContext context) => const Lesson08TodoApp(),
  ),
];

/// 首页：课程列表
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter 入门 8 课'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        // 多出的一项用来放顶部的说明卡片
        itemCount: kLessons.length + 1,
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return _IntroCard(theme: theme);
          }

          final Lesson lesson = kLessons[index - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  lesson.code,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              title: Text(
                lesson.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(lesson.subtitle),
              ),
              trailing: Icon(lesson.icon, color: theme.colorScheme.primary),
              onTap: () {
                // 打开这一课的页面。lesson.builder 就是"怎么造这个页面"的函数。
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: lesson.builder),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// 首页顶部的使用说明
class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '怎么用这个 Demo',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '从 01 顺着往下看，每课页面里都有可以点、可以滑的东西。\n'
            '重点是打开 lib/lessons/ 里的源码，边看注释边改代码，改完保存，'
            '界面会立刻热重载 —— 这就是 Flutter 学得最快的方式。\n'
            '每课最后都有一个「动手练习」，做完再进入下一课。',
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.7,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
