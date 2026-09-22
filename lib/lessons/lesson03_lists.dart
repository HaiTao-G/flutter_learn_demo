import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 3 课】列表与网格
///
/// 真实 App 里最常见的界面就是"一列数据"。Flutter 提供了几种写法：
///
///   ListView(children: [...])     适合条目固定、数量很少（比如 5 个以内）
///   ListView.builder(...)         适合数量多、会变化的数据 ← 重点掌握
///   ListView.separated(...)       同上，但可以自动插入分隔线
///   GridView.count / .builder     网格布局
///
/// 核心思想：**只造看得见的那些条目**。ListView.builder 会随着滚动动态创建和回收，
/// 所以哪怕有 10000 条数据，也不会一次性全部渲染出来。
class Lesson03Lists extends StatefulWidget {
  const Lesson03Lists({super.key});

  @override
  State<Lesson03Lists> createState() => _Lesson03ListsState();
}

class _Lesson03ListsState extends State<Lesson03Lists> {
  /// 用 List.generate 快速造 10 条测试数据
  final List<String> _items = List<String>.generate(10, (int i) => '列表项 ${i + 1}');

  int _refreshCount = 0;

  /// 下拉刷新时执行：这里用 Future.delayed 假装在等网络
  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return; // 异步结束后页面可能已经被关掉了，先判断一下更安全
    setState(() {
      _refreshCount++;
      _items.insert(0, '刷新的第 $_refreshCount 条');
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '03 列表 ListView',
      intro: '列表可能是 App 里出现最多的界面：聊天记录、商品列表、设置页……'
          '这一课掌握 ListView.builder 的用法，以及"嵌套滚动"这个必踩的坑。',
      children: [
        const SectionTitle('1. 下拉刷新 + ListView.builder'),
        // 给一个固定高度，让列表自己滚动，RefreshIndicator 才能正常工作
        SizedBox(
          height: 260,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              // itemCount 决定条目数量
              itemCount: _items.length,
              itemBuilder: (BuildContext context, int index) {
                final String title = _items[index];
                // Dismissible 让条目可以左右滑动删除
                return Dismissible(
                  key: ValueKey<String>(title),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: scheme.errorContainer,
                    child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
                  ),
                  onDismissed: (_) {
                    setState(() => _items.removeAt(index));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text('已删除：$title')));
                  },
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(title),
                    subtitle: const Text('左滑可以删除这一条'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                );
              },
            ),
          ),
        ),
        const NoteBox(
          '试试下拉这个列表 —— onRefresh 返回一个 Future，Flutter 会等它结束才收起转圈动画。'
          '写接口请求时，把网络请求的 Future 直接返回即可。',
        ),

        const SectionTitle('2. 嵌套列表：为什么要写 shrinkWrap'),
        // 外层 LessonScaffold 本身就是一个 ListView，这里是"列表套列表"。
        // 直接嵌套会让两边都想滚动，Flutter 会报错或者高度算不出来。
        // 解决办法：内层加 shrinkWrap: true（让高度由内容决定）
        //          + physics: NeverScrollableScrollPhysics()（禁止它自己滚动）
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          itemBuilder: (BuildContext context, int index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.article_outlined),
                title: Text('嵌套的条目 ${index + 1}'),
                onTap: () {},
              ),
            );
          },
        ),

        const SectionTitle('3. GridView 网格'),
        GridView.count(
          // 和上面一个道理：不写这两行就会报 "Vertical viewport was given unbounded height"
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: List<Widget>.generate(6, (int i) {
            return Container(
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text('格子 ${i + 1}'),
            );
          }),
        ),

        const SectionTitle('4. 长列表为什么不怕卡'),
        const NoteBox(
          'ListView.builder 是"懒加载"的：屏幕外的条目根本不会被创建。'
          '上面这段 GridView 用 List.generate 一次性造了 6 个，数据量大时应该改成 GridView.builder。'
          '另外每个条目都应该有 key（上面 Dismissible 用了 ValueKey），'
          '这样 Flutter 才知道"哪个 Widget 对应哪条数据"，删除时不会错位。',
        ),
        const NoteBox(
          '动手练习：把 _items 改成 List.generate(2000, ...)，编译后再滑动试试手感 —— '
          '你会发现依然很流畅，这就是懒加载的功劳。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}
