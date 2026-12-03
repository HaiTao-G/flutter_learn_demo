import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 6 课：命令式路由栈（[Navigator]）、强类型传参与异步结果回传。
///
/// 【核心机制解析（把“打开新页面”看作一次异步函数调用）】：
/// - [Navigator] 内部维护一个后进先出（LIFO）的 `Route` 栈（类似 `Deque<Route>`）：
///   - `push<T>(route)`：压栈打开新页面，并立即返回一个 `Future<T?>`；
///   - `pop<T>(result)`：弹栈销毁当前页，并将 `result` 作为上面那个 `Future<T?>` 的返回值解开挂起！
/// - **为什么返回类型是可空的 `T?`？**
///   因为用户可能不点你的“确定”按钮，而是直接按系统物理返回键或左上角返回箭头退出，此时默认返回 `null`。
/// - **进阶提示**：中大型项目若涉及外部 URL 深度链接（Deep Link）或 Web 浏览器地址栏同步，
///   通常会在此基础上引入官方声明式路由包 `go_router`。
class Lesson06Navigation extends StatefulWidget {
  /// 创建第 6 课页面 [Lesson06Navigation]。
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

  String _feedback = '尚未收到子页面或弹层的回传结果';

  @override
  Widget build(BuildContext context) {
    return LessonScaffold(
      title: '06 页面跳转 Navigator',
      intro:
          'Flutter 中整页路由、居中对话框（Dialog）和底部抽屉（BottomSheet）共享同一套路由栈模型：'
          '全部通过构造函数正向传参，通过 `await push / showXxx` + `pop(result)` 逆向回传结果。',
      children: <Widget>[
        const SectionTitle('1. 子路由回传状态展示区'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(_feedback),
        ),

        const SectionTitle('2. 整页路由跳转：构造传参 + 泛型结果回传'),
        ..._products.map((String name) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(name),
              subtitle: const Text('点击压入详情页，打分后返回'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openDetail(name),
            ),
          );
        }),

        const SectionTitle('3. 模态底部弹层（showModalBottomSheet）'),
        FilledButton.tonalIcon(
          onPressed: _openSheet,
          icon: const Icon(Icons.vertical_align_bottom),
          label: const Text('打开底部视图切换器'),
        ),

        const SectionTitle('4. 模态确认对话框（showDialog）'),
        FilledButton.tonalIcon(
          onPressed: _openDialog,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('打开二次确认弹窗'),
        ),

        const NoteBox(
          '三种路由形态选型：\n'
          '· `MaterialPageRoute` —— 承载独立完整上下文的二级页面；\n'
          '· `showModalBottomSheet` —— 适合移动端单手操作的单项选择、筛选面板或分享菜单；\n'
          '· `showDialog` —— 阻断式高优提醒（如删除不可逆确认）。',
        ),
        const NoteBox(
          '异步上下文安全守则（`use_build_context_synchronously`）：\n'
          '`await Navigator.push(...)` 挂起期间可能过去几秒甚至几分钟，恢复执行时务必先检查 `if (!mounted) return;`，'
          '确认当前 State 仍挂载在组件树上后再调用 `setState` 或使用 `context`。',
          icon: Icons.warning_amber_outlined,
        ),
      ],
    );
  }

  Future<void> _openDetail(String name) async {
    // 显式声明泛型 `<int>`，编译期约束详情页 pop 回传的数据类型必须是 int（或未传值时的 null）。
    final int? score = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (BuildContext context) => _DetailPage(productName: name),
      ),
    );

    if (!mounted) return;

    setState(() {
      _feedback = score == null
          ? '「$name」未提交评分（直接返回，收到 null）'
          : '收到详情页回传：你给「$name」打了 $score 分';
    });
  }

  Future<void> _openSheet() async {
    final String? choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        // SafeArea 自动避开全面屏底部的手势横条（Home Indicator）安全区。
        return SafeArea(
          child: Column(
            // MainAxisSize.min 使 Column 高度包裹内容即可，避免占满整个屏幕高度。
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('选择列表展示布局'),
              ),
              ListTile(
                leading: const Icon(Icons.grid_view_outlined),
                title: const Text('网格视图'),
                onTap: () => Navigator.of(sheetContext).pop('网格视图'),
              ),
              ListTile(
                leading: const Icon(Icons.view_list_outlined),
                title: const Text('列表视图'),
                onTap: () => Navigator.of(sheetContext).pop('列表视图'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (!mounted || choice == null) return;
    setState(() => _feedback = '底部弹层回传：已切换为「$choice」');
  }

  Future<void> _openDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('确认执行归档？'),
          content: const Text(
            '对话框同样压入在路由栈上，通过 pop(true/false) 返回布尔结果；点击遮罩空白处则返回 null。',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('确认'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed == null) return;
    setState(() {
      _feedback = confirmed ? '对话框回传：用户点击了「确认」' : '对话框回传：用户点击了「取消」';
    });
  }
}

// 二级商品详情页：通过不可变构造字段接收参数。
class _DetailPage extends StatefulWidget {
  const _DetailPage({required this.productName});

  final String productName;

  @override
  State<_DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<_DetailPage> {
  int _score = 5;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      // 在 State 子类中，通过内置属性 `widget` 访问关联的 StatefulWidget 配置实例（如 `widget.productName`）。
      appBar: AppBar(title: Text(widget.productName)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '「${widget.productName}」服务评价',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              '正向传参：通过构造函数强类型注入（彻底告别 Android Intent Bundle 拼字符串 Key 的容易拼错与类型强转风险）。',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),
            Text('当前评分：$_score 星', style: theme.textTheme.titleMedium),
            Slider(
              value: _score.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_score 星',
              onChanged: (double value) =>
                  setState(() => _score = value.round()),
            ),
            // Spacer 等价于 `Expanded(child: SizedBox.shrink())`，自动撑开中间空白将按钮推至页面底部。
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_score),
              child: const Text('提交评分并返回上一页'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('放弃评分直接返回（返回 null）'),
            ),
          ],
        ),
      ),
    );
  }
}
