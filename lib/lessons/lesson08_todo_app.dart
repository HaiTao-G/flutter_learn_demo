import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 8 课】综合实战：待办清单
///
/// 前面七课的知识点，在这里全部串起来：
///   · 列表渲染      ListView / ListTile
///   · 状态管理      ChangeNotifier + ListenableBuilder
///   · 表单输入      对话框里的 TextField
///   · 交互反馈      滑动删除、SnackBar
///   · 条件渲染      根据过滤条件和数据是否为空显示不同内容
///
/// 代码分层也很典型：数据层（_TodoStore）和界面层（页面 Widget）分开，
/// 界面只管"显示成什么样"，所有增删改都通过 Store 的方法走。
class Lesson08TodoApp extends StatefulWidget {
  const Lesson08TodoApp({super.key});

  @override
  State<Lesson08TodoApp> createState() => _Lesson08TodoAppState();
}

class _Lesson08TodoAppState extends State<Lesson08TodoApp> {
  final _TodoStore _store = _TodoStore();
  _TodoFilter _filter = _TodoFilter.all;

  @override
  void initState() {
    super.initState();
    // 预置两条示例任务，免得你打开时看到一片空白
    _store.add('把 Flutter 入门八课过一遍');
    _store.add('动手改一改第 2 课的布局代码');
  }

  @override
  void dispose() {
    // _TodoStore 是 ChangeNotifier，同样需要释放
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LessonScaffold(
      title: '08 综合实战：待办清单',
      intro: '这一课没有新知识点，全是前面用过的零件。'
          '试着用它管理你今天的学习计划：右下角加任务、点一下打勾、向左滑删除。'
          '能独立照着写出这一页，Flutter 就算入门了。',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTodo,
        icon: const Icon(Icons.add),
        label: const Text('新任务'),
      ),
      children: <Widget>[
        // 整个界面都挂在这一个 ListenableBuilder 上：
        // _store 一调用 notifyListeners，下面的内容就自动重画
        ListenableBuilder(
          listenable: _store,
          builder: (BuildContext context, Widget? child) {
            // 根据当前过滤条件筛出要显示的条目
            final List<_Todo> visible = _store.todos.where((_Todo todo) {
              switch (_filter) {
                case _TodoFilter.all:
                  return true;
                case _TodoFilter.active:
                  return !todo.done;
                case _TodoFilter.done:
                  return todo.done;
              }
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildStatsCard(theme),
                const SizedBox(height: 14),
                _buildFilterChips(),
                const SizedBox(height: 10),
                if (visible.isEmpty)
                  _buildEmptyState(theme)
                else
                  ...visible.map((_Todo todo) => _buildTodoTile(todo, theme)),
              ],
            );
          },
        ),
        const NoteBox(
          '为什么状态要放在 _TodoStore 里，而不是页面自己的 setState 里？\n\n'
          '因为"待办数据"和"页面"是两件事。数据放在独立的类里，'
          '将来想让首页显示"今日待办数量"、或者做本地持久化，都不用动界面代码。\n'
          '这就是所谓"状态提升"和"关注点分离"的雏形。',
        ),
        const NoteBox(
          '进阶方向：给 _TodoStore 加上读写本地存储（shared_preferences 包），'
          'App 重启后数据不丢；再试试引入 Provider 或 Riverpod，'
          '把 _store 从页面里挪到全局，多个页面就能共享同一份数据了。',
        ),
      ],
    );
  }

  /// 顶部统计卡片
  Widget _buildStatsCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '还剩 ${_store.remaining} 件待办',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '已完成 ${_store.finished} 件',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _store.finished == 0 ? null : _clearFinished,
            child: const Text('清除已完成'),
          ),
        ],
      ),
    );
  }

  /// 过滤条
  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: _TodoFilter.values.map((_TodoFilter item) {
        return ChoiceChip(
          label: Text(switch (item) {
            _TodoFilter.all => '全部',
            _TodoFilter.active => '未完成',
            _TodoFilter.done => '已完成',
          }),
          selected: _filter == item,
          onSelected: (_) => setState(() => _filter = item),
        );
      }).toList(),
    );
  }

  /// 一条待办
  Widget _buildTodoTile(_Todo todo, ThemeData theme) {
    return Dismissible(
      // key 要能唯一标识这条数据，用对象本身做 key 最稳妥
      key: ObjectKey(todo),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.delete_outline, color: theme.colorScheme.onErrorContainer),
      ),
      onDismissed: (_) {
        _store.remove(todo);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('已删除「${todo.title}」')));
      },
      child: CheckboxListTile(
        value: todo.done,
        onChanged: (_) => _store.toggle(todo),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        title: Text(
          todo.title,
          style: todo.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.outline,
                )
              : null,
        ),
      ),
    );
  }

  /// 空状态：列表没数据时给个友好提示，而不是一片空白
  Widget _buildEmptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(Icons.inbox_outlined, size: 52, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            switch (_filter) {
              _TodoFilter.all => '还没有任何任务，点右下角添加一条',
              _TodoFilter.active => '太棒了，没有未完成的任务',
              _TodoFilter.done => '还没有完成任何任务',
            },
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  /// 弹出对话框输入新任务
  Future<void> _addTodo() async {
    final TextEditingController controller = TextEditingController();
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('新增任务'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: '例如：跑通第 3 课的列表代码',
            ),
            onSubmitted: (String value) => Navigator.of(context).pop(value),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('添加'),
            ),
          ],
        );
      },
    );

    // 对话框关掉之后再释放 controller
    controller.dispose();

    if (title == null) return; // 用户点了取消
    _store.add(title); // add 内部会过滤空字符串
  }

  Future<void> _clearFinished() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('清除已完成的任务？'),
          content: Text('将删除 ${_store.finished} 条已完成的任务，此操作不可撤销。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('确定删除'),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      _store.clearFinished();
    }
  }
}

/// 过滤条件
enum _TodoFilter { all, active, done }

/// 一条待办任务
class _Todo {
  _Todo(this.title);

  final String title;
  bool done = false;
}

/// 数据仓库：所有对数据的修改都必须经过这里
///
/// 继承 ChangeNotifier 之后就有了两个能力：
///   notifyListeners()   喊一声"数据变了"
///   addListener()       听这声喊（ListenableBuilder 内部帮你做了）
class _TodoStore extends ChangeNotifier {
  final List<_Todo> _todos = <_Todo>[];

  /// 对外只给只读视图，防止界面绕过方法直接改列表
  List<_Todo> get todos => List<_Todo>.unmodifiable(_todos);

  int get remaining => _todos.where((_Todo todo) => !todo.done).length;
  int get finished => _todos.length - remaining;

  void add(String title) {
    final String text = title.trim();
    if (text.isEmpty) {
      return; // 空任务直接忽略
    }
    _todos.insert(0, _Todo(text)); // 新任务排在最前面
    notifyListeners();
  }

  void toggle(_Todo todo) {
    todo.done = !todo.done;
    notifyListeners();
  }

  void remove(_Todo todo) {
    _todos.remove(todo);
    notifyListeners();
  }

  void clearFinished() {
    _todos.removeWhere((_Todo todo) => todo.done);
    notifyListeners();
  }
}
