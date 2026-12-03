import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 8 课：综合实战 —— 分层解耦的待办清单（View + Store/ViewModel + Immutable Entity）。
///
/// 【软件工程分层映射（对照后端 MVC / DDD 思想）】：
/// - **`_Todo`（领域值对象 / Java Record）**：所有字段均为 `final`，状态修改通过 `copyWith` 生成新实例，彻底杜绝视图层绕过业务规则私自篡改内存对象。
/// - **`_TodoStore`（状态仓库 / ViewModel）**：继承 [ChangeNotifier]（标准观察者模式），封装增删改查与统计逻辑，数据变更后调用 `notifyListeners()` 广播事件。
/// - **`Lesson08TodoApp`（纯视图层 View）**：通过 [ListenableBuilder] 订阅 `_TodoStore`，自身只负责展示与将用户操作转发给 Store。
class Lesson08TodoApp extends StatefulWidget {
  /// 创建第 8 课综合实战页面 [Lesson08TodoApp]。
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
    _store.add('通读 Flutter 入门 8 课源码与架构注释');
    _store.add('尝试修改第 2 课布局对齐参数并热重载验证');
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LessonScaffold(
      title: '08 综合实战：待办清单',
      intro:
          '本课将列表、唯一 Key、弹窗路由、生命周期管理与状态分层融为一体。'
          '重点体会“不可变实体 + 单向状态仓库”如何让前端代码拥有后端同等的清晰边界。',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTodo,
        icon: const Icon(Icons.add),
        label: const Text('新增待办'),
      ),
      children: <Widget>[
        // 订阅 _store：每当 Store 调用 notifyListeners()，仅重建此 builder 内部视图。
        ListenableBuilder(
          listenable: _store,
          builder: (BuildContext context, Widget? child) {
            // 使用 Dart 3 的穷尽式 switch 表达式（与 Java 21 Pattern Matching switch 完全一致！）：
            // 如果未来枚举 `_TodoFilter` 新增了第 4 个值而此处漏写，编译器会直接报错，无需写易漏的 default。
            final List<_Todo> visible = _store.todos.where((_Todo todo) {
              return switch (_filter) {
                _TodoFilter.all => true,
                _TodoFilter.active => !todo.done,
                _TodoFilter.done => todo.done,
              };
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
          '防御性封装细节：\n'
          '1. `_TodoStore.todos` 返回 `List.unmodifiable`，且元素 `_Todo` 的所有字段都是 `final` —— 哪怕调用方拿到列表也无法执行 `todos[0].done = true` 破坏状态一致性；\n'
          '2. 新增任务的输入框被封装在独立的 `_AddTodoDialog` 组件内部，由弹窗自身的 `State.dispose()` 在退场动画彻底结束后释放 `TextEditingController`，避免过早释放引发红屏报错。',
        ),
        const NoteBox(
          '下一步进阶路线：\n'
          '1. 接入本地键值存储 `shared_preferences` 或轻量 SQLite 库 `drift`（类似 MyBatis/JPA 类型安全持久层）实现离线持久化；\n'
          '2. 接入 `dio` 将 `_TodoStore` 改造为调用你的 Java 后端接口；\n'
          '3. 学习 `go_router` + `flutter_riverpod` 搭建企业级多模块工程。',
          icon: Icons.rocket_launch_outlined,
        ),
      ],
    );
  }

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
                  '待完成 ${_store.remaining} 项',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '已完成 ${_store.finished} 项',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            // 当没有已完成任务时传入 null，按钮自动置灰禁用。
            onPressed: _store.finished == 0 ? null : _clearFinished,
            child: const Text('清理已完成'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: _TodoFilter.values.map((_TodoFilter item) {
        return ChoiceChip(
          label: Text(switch (item) {
            _TodoFilter.all => '全部',
            _TodoFilter.active => '进行中',
            _TodoFilter.done => '已完成',
          }),
          selected: _filter == item,
          onSelected: (_) => setState(() => _filter = item),
        );
      }).toList(),
    );
  }

  Widget _buildTodoTile(_Todo todo, ThemeData theme) {
    return Dismissible(
      // 使用实体不可变自增主键作为 ValueKey，即使对象通过 copyWith 产生新实例，同一条业务记录的 Key 依然恒定不变！
      key: ValueKey<int>(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        _store.removeById(todo.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('已删除「${todo.title}」')));
      },
      child: CheckboxListTile(
        value: todo.done,
        onChanged: (_) => _store.toggleById(todo.id),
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

  Widget _buildEmptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.inbox_outlined,
            size: 52,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            switch (_filter) {
              _TodoFilter.all => '暂无待办任务，点击右下角“新增待办”创建',
              _TodoFilter.active => '所有任务均已完成',
              _TodoFilter.done => '尚无已完成的任务',
            },
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addTodo() async {
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const _AddTodoDialog(),
    );

    if (!mounted || title == null) return;
    _store.add(title);
  }

  Future<void> _clearFinished() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('清理已完成任务？'),
          content: Text('即将永久移除 ${_store.finished} 条已完成记录，该操作不可撤销。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('确认移除'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (confirmed ?? false) {
      _store.clearFinished();
    }
  }
}

// 独立的输入弹窗组件：将 TextEditingController 的生命周期严格绑定在弹窗自身的 State 中。
// 避免在父页面 `await showDialog` 返回瞬间过早调用 `controller.dispose()`（此时弹窗关闭淡出动画尚未结束，TextField 仍在读取 controller）。
class _AddTodoDialog extends StatefulWidget {
  const _AddTodoDialog();

  @override
  State<_AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<_AddTodoDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('新增待办任务'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: '例如：阅读第 7 课异步事件循环机制'),
        onSubmitted: (String value) => Navigator.of(context).pop(value),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('添加'),
        ),
      ],
    );
  }
}

// 列表筛选维度枚举。
enum _TodoFilter { all, active, done }

// 不可变待办任务实体（等价于 Java `record Todo(int id, String title, boolean done)`）。
class _Todo {
  const _Todo({required this.id, required this.title, this.done = false});

  final int id;
  final String title;
  final bool done;

  // 状态演进方法：基于当前不可变实例派生出修改后的新实例。
  _Todo copyWith({String? title, bool? done}) {
    return _Todo(id: id, title: title ?? this.title, done: done ?? this.done);
  }
}

// 领域状态仓库（继承 ChangeNotifier 实现观察者发布/订阅机制）。
class _TodoStore extends ChangeNotifier {
  int _nextId = 1;
  final List<_Todo> _todos = <_Todo>[];

  // 返回不可变列表视图；配合不可变的 `_Todo` 元素，实现真正的深度只读保护。
  List<_Todo> get todos => List<_Todo>.unmodifiable(_todos);

  int get remaining => _todos.where((_Todo todo) => !todo.done).length;
  int get finished => _todos.length - remaining;

  void add(String rawTitle) {
    final String text = rawTitle.trim();
    if (text.isEmpty) {
      return;
    }
    _todos.insert(0, _Todo(id: _nextId++, title: text));
    notifyListeners();
  }

  void toggleById(int id) {
    final int index = _todos.indexWhere((_Todo t) => t.id == id);
    if (index == -1) return;
    final _Todo current = _todos[index];
    _todos[index] = current.copyWith(done: !current.done);
    notifyListeners();
  }

  void removeById(int id) {
    _todos.removeWhere((_Todo t) => t.id == id);
    notifyListeners();
  }

  void clearFinished() {
    _todos.removeWhere((_Todo todo) => todo.done);
    notifyListeners();
  }
}
