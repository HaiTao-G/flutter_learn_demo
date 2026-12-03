import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 3 课：滚动视口、按需懒加载（[ListView.builder]）与列表项唯一 [Key] 机制。
///
/// 【性能与正确性核心要点】：
/// 1. **视口虚拟化（Viewport Virtualization）**：
///    - `ListView(children: [...])` 会在构建阶段一次性实例化全部子组件（类似 `SELECT *` 全量加载进内存），仅适用于少量固定菜单项。
///    - [ListView.builder] 采用按需回调机制，仅实例化当前屏幕可见区域（及少量预加载缓冲区 cacheExtent）内的条目，滑出视口后自动回收复用，轻松支撑万级列表。
/// 2. **列表增删必须绑定稳定的业务主键 [Key]**：
///    切忌用列表下标 `index` 或可能重复的标题文本作为 [Dismissible] 的 Key，否则增删或重排时会导致 Element 与数据错位甚至报重复 Key 红屏异常。
class Lesson03Lists extends StatefulWidget {
  /// 创建第 3 课页面 [Lesson03Lists]。
  const Lesson03Lists({super.key});

  @override
  State<Lesson03Lists> createState() => _Lesson03ListsState();
}

class _Lesson03ListsState extends State<Lesson03Lists> {
  // 自增主键序列（模拟数据库自增主键 ID，确保每条记录在全生命周期内标识绝对唯一）。
  int _nextId = 11;
  int _refreshCount = 0;

  late final List<_FeedItem> _items = List<_FeedItem>.generate(
    10,
    (int i) => _FeedItem(id: i + 1, title: '初始列表项 #${i + 1}'),
  );

  // 模拟下拉刷新网络请求：返回 Future<void>，RefreshIndicator 会在 Future 完成时自动收起加载动画。
  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    // 【关键防御】：异步挂起（await）期间，用户可能已经点击返回键退出了当前页面。
    // 若此时对应的 Element 已卸载（!mounted），再调用 setState 会抛出异常。
    if (!mounted) return;

    setState(() {
      _refreshCount++;
      _items.insert(
        0,
        _FeedItem(id: _nextId++, title: '下拉刷新新增项（第 $_refreshCount 次刷新）'),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '03 列表 ListView',
      intro:
          '列表是业务系统最高频的视图形态。本课重点掌握按需懒加载（builder）、唯一主键（ValueKey）'
          '以及嵌套滚动冲突（Unbounded Height）的标准解法。',
      children: <Widget>[
        const SectionTitle('1. 下拉刷新 + 懒加载列表 + 左滑删除'),
        // 外层 LessonScaffold 本身已经是可滚动的 ListView，
        // 给局部子列表包裹固定高度的 SizedBox，使其拥有独立的滚动视口，从而正常响应下拉刷新手势。
        SizedBox(
          height: 260,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (BuildContext context, int index) {
                final _FeedItem item = _items[index];
                return Dismissible(
                  // 使用不可变且全局唯一的实体 ID 作为 ValueKey（切勿使用可能重名的 title 或会变动的 index）。
                  key: ValueKey<int>(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: scheme.errorContainer,
                    child: Icon(
                      Icons.delete_outline,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  onDismissed: (_) {
                    // 按主键 ID 删除而非 removeAt(index)，防止连续快速滑动删除多项时因闭包捕获旧下标而删错条目。
                    setState(() {
                      _items.removeWhere((_FeedItem e) => e.id == item.id);
                    });
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text('已删除：${item.title}')),
                      );
                  },
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${item.id}')),
                    title: Text(item.title),
                    subtitle: const Text('向左滑动可移除当前条目'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                );
              },
            ),
          ),
        ),
        const NoteBox(
          '为什么上面删除用 `removeWhere((e) => e.id == item.id)` 而不是 `removeAt(index)`？\n'
          '因为滑动退场动画有过渡时长，若用户快速连滑两条，旧回调闭包里的 `index` 可能已过期，按唯一主键删除才是幂等安全的做法。',
        ),

        const SectionTitle('2. 嵌套列表与“无界高度”异常'),
        // 经典报错："Vertical viewport was given unbounded height"（垂直滚动视口拿到了无限大高度约束）。
        // 原因：外层 ListView 在垂直方向允许子组件无限延伸，若内层 ListView 也想撑满父级，两者无法计算出确定高度。
        // 小数据量解法：
        //   shrinkWrap: true —— 让内层列表先遍历所有子项算出实际总高度（注意：这会退化为 O(N) 全量布局，失去懒加载优势！）；
        //   physics: NeverScrollableScrollPhysics() —— 禁用内层独立滚动，统一交给外层页面滚动。
        // 大数据量多列表混排请改用 `CustomScrollView` + `SliverList` / `SliverGrid`。
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          itemBuilder: (BuildContext context, int index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.article_outlined),
                title: Text('内嵌静态子列表项 ${index + 1}'),
                onTap: () {},
              ),
            );
          },
        ),

        const SectionTitle('3. GridView 二维网格布局'),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // 交叉轴（水平方向）固定均分为 3 列。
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
              child: Text('宫格 ${i + 1}'),
            );
          }),
        ),

        const SectionTitle('4. 列表选型速查'),
        const NoteBox(
          '· 少量固定菜单（< 10 项）：`Column` 或 `ListView(children: [...])`\n'
          '· 动态长列表：`ListView.builder`（需要分隔线则用 `ListView.separated`）\n'
          '· 动态长网格：`GridView.builder`\n'
          '· 吸顶头部 + 宫格 + 瀑布流复合滚动页：`CustomScrollView` + `Sliver` 家族组件。',
        ),
        const NoteBox(
          '动手练习：将上方 `_items` 的初始数量从 `10` 改为 `5000`（记得同步把 `_nextId` 改为 `5001`），'
          '运行后快速滚动列表，体验视口懒加载在大数据量下的 60/120fps 帧率表现。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

// 列表项不可变领域实体。
class _FeedItem {
  const _FeedItem({required this.id, required this.title});

  final int id;
  final String title;
}
