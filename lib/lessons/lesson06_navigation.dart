import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 6 课】页面跳转与传参
///
/// Flutter 的"页面"本身就是一个 Widget，跳转靠 Navigator 这个"路由栈"来管理。
///
///   Navigator.push()   往栈顶压一个新页面
///   Navigator.pop()    把栈顶页面弹出去（返回上一页）
///
/// 传参数靠构造函数，往回带数据靠 pop(值)。
/// pop 传入的值会作为 push 返回的 Future 的结果，所以可以 await 拿到它。
class Lesson06Navigation extends StatefulWidget {
  const Lesson06Navigation({super.key});

  @override
  State<Lesson06Navigation> createState() => _Lesson06NavigationState();
}

class _Lesson06NavigationState extends State<Lesson06Navigation> {
  static const List<String> _products = <String>[
    '机械键盘',
    '人体工学椅',
    '显示器支架',
    '降噪耳机',
  ];

  /// 用来展示"从别的页面带回来的数据"
  String _feedback = '还没有从其他页面带回过数据';

  @override
  Widget build(BuildContext context) {
    return LessonScaffold(
      title: '06 页面跳转 Navigator',
      intro: '点击下面的条目进入详情页，在详情页打个分再返回 —— '
          '注意看这一行文字怎么被详情页的数据更新掉。这就是"页面间通信"最基础的形态。',
      children: <Widget>[
        const SectionTitle('1. 当前状态（由子页面返回的数据驱动）'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(_feedback),
        ),

        const SectionTitle('2. 跳转并传参 / 返回并带数据'),
        ..._products.map((String name) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.headphones_outlined),
              title: Text(name),
              subtitle: const Text('点击进入详情页打分'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetail(name),
            ),
          );
        }),

        const SectionTitle('3. 底部弹层 showModalBottomSheet'),
        FilledButton.tonalIcon(
          onPressed: _openSheet,
          icon: const Icon(Icons.vertical_align_bottom),
          label: const Text('打开底部选择器'),
        ),

        const SectionTitle('4. 对话框 showDialog'),
        FilledButton.tonalIcon(
          onPressed: _openDialog,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('打开确认对话框'),
        ),

        const NoteBox(
          '三种"新页面"的区别：\n'
          '· MaterialPageRoute —— 标准整页跳转，会盖满屏幕，有返回箭头\n'
          '· showDialog —— 居中弹窗，用于确认、提示\n'
          '· showModalBottomSheet —— 从底部滑上来，用于选项列表、分享面板\n'
          '它们的本质都是往路由栈里压入一层，返回值都可以 pop 出来。',
        ),
        const NoteBox(
          '坑点提醒：await 一个跳转之后，原来的页面可能已经被销毁了，'
          '所以拿到结果后要先写 if (!mounted) return; 再操作界面。'
          '这也是 Flutter 会给你黄色波浪线提醒的地方。',
          icon: Icons.warning_amber_outlined,
        ),
      ],
    );
  }

  /// 进入详情页，并接收详情页返回的评分
  Future<void> _openDetail(String name) async {
    // push 的泛型 <int> 表示"这个页面会返回 int"，返回值的类型就是 int?
    final int? score = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (BuildContext context) => _DetailPage(productName: name),
      ),
    );

    // await 之后先确认页面还活着
    if (!mounted) return;

    setState(() {
      _feedback = score == null
          ? '「$name」你没有打分就直接返回了'
          : '你给「$name」打了 $score 分';
    });
  }

  Future<void> _openSheet() async {
    final String? choice = await showModalBottomSheet<String>(
      context: context,
      // 顶部出现一条小拖拽条，Material 3 的标准样式
      showDragHandle: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min, // 高度由内容决定，不要撑满
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('选择一种查看方式'),
              ),
              ListTile(
                leading: const Icon(Icons.grid_view_outlined),
                title: const Text('网格视图'),
                onTap: () => Navigator.of(context).pop('网格视图'),
              ),
              ListTile(
                leading: const Icon(Icons.view_list_outlined),
                title: const Text('列表视图'),
                onTap: () => Navigator.of(context).pop('列表视图'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (!mounted || choice == null) return;
    setState(() => _feedback = '底部弹层返回：你选了「$choice」');
  }

  Future<void> _openDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认操作'),
          content: const Text('对话框也是一种页面，同样可以用 pop 把用户的选择带回来。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed == null) return;
    setState(() {
      _feedback = confirmed ? '你在对话框里点了「确定」' : '你在对话框里点了「取消」';
    });
  }
}

/// 详情页：负责显示传入的数据，并在退出时把评分还给上一页
class _DetailPage extends StatefulWidget {
  const _DetailPage({required this.productName});

  final String productName;

  @override
  State<_DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<_DetailPage> {
  int _score = 3;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.productName)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              // 在 State 里访问 Widget 上的字段，必须用 widget.xxx
              '这是「${widget.productName}」的详情页',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              '上一页通过构造函数把商品名传了进来，这一页通过 Navigator.pop 把评分还回去。',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),
            Text(
              '给它打个分：$_score 分',
              style: theme.textTheme.titleMedium,
            ),
            Slider(
              value: _score.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_score',
              onChanged: (double value) =>
                  setState(() => _score = value.round()),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_score),
              child: const Text('返回，并把评分带回去'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              // 不传值直接 pop，上一页收到的就是 null
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('直接返回（不带数据）'),
            ),
          ],
        ),
      ),
    );
  }
}
