import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 4 课：状态生命周期（[StatefulWidget]）、单向数据流与局部精确刷新。
///
/// 【为什么 StatefulWidget 要拆成两个类？（Java 视角深度解析）】：
/// - **[StatefulWidget] 本身依然是不可变的（所有字段 `final`）**：父组件重建时会频繁销毁并创建新的 Widget 配置实例。
/// - **[State] 对象则是长生命周期的（常驻在 Element 节点上）**：持有真正可变的状态字段。
/// - 类比后端生命周期：
///   - [State.initState] ≈ Spring Bean 的 `@PostConstruct`（挂载入树时仅执行一次，适合初始化监听器或首屏请求）；
///   - [State.didUpdateWidget] ≈ 父级传入的新配置变更回调；
///   - [State.dispose] ≈ `@PreDestroy` / `Closeable.close()`（从树上永久卸载时执行，必须在此释放控制器、流、定时器，防止内存泄漏）。
class Lesson04State extends StatefulWidget {
  /// 创建第 4 课页面 [Lesson04State]。
  const Lesson04State({super.key});

  @override
  State<Lesson04State> createState() => _Lesson04StateState();
}

class _Lesson04StateState extends State<Lesson04State> {
  // 页面级状态字段（通过 setState 驱动当前整个 _Lesson04StateState.build 重新执行）。
  int _count = 0;
  bool _enabled = true;
  double _progress = 0.3;

  // 细粒度可监听值容器（基于观察者模式）：修改 `.value` 时只通知订阅它的 ListenableBuilder 重建，不触发整页 build()。
  final ValueNotifier<int> _likes = ValueNotifier<int>(0);

  @override
  void dispose() {
    // 铁律：谁创建（new）的可监听对象 / 控制器，谁负责在 dispose() 中释放监听器表。
    _likes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '04 状态 State 与 setState',
      intro:
          '声明式 UI 公式：UI = f(State)。setState() 的本质是将当前 Element 标记为 dirty（脏节点），'
          '等待下一帧 VSync 信号到来时重新调用 build() 生成新配置树。',
      children: <Widget>[
        const SectionTitle('1. 基础响应式：setState 标记脏节点'),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: <Widget>[
              Text(
                '$_count',
                style: Theme.of(context).textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  OutlinedButton.icon(
                    // 注意：setState 的回调必须是同步函数（不能加 async），状态变更应立即完成。
                    onPressed: () => setState(() => _count--),
                    icon: const Icon(Icons.remove),
                    label: const Text('减一'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () => setState(() => _count++),
                    icon: const Icon(Icons.add),
                    label: const Text('加一'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const NoteBox(
          '常见误区：直接执行 `_count++` 而不包裹在 `setState(() { ... })` 中，内存值虽然变了，'
          '但框架未收到脏节点标记（`markNeedsBuild`），屏幕不会发生任何重绘。',
        ),

        const SectionTitle('2. 状态提升（Lifting State Up）与单向数据流'),
        // 当多个兄弟子组件需要共享同一份数据时，将状态提升到它们最近的公共父节点统一持有：
        // · 数据向下流（Props Down）：通过构造函数参数把 `_count` 传给 `_CounterDisplay`；
        // · 事件向上冒（Events Up）：通过 `VoidCallback` 回调把点击意图通知父组件修改状态。
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _CounterButton(
              icon: Icons.remove_circle_outline,
              onTap: () => setState(() => _count--),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: _CounterDisplay(value: _count),
            ),
            _CounterButton(
              icon: Icons.add_circle_outline,
              onTap: () => setState(() => _count++),
            ),
          ],
        ),
        const NoteBox(
          '保持单一事实来源（Single Source of Truth）：子组件无状态化后非常纯粹，既方便复用，也极易编写单元测试。',
        ),

        const SectionTitle('3. 局部精确刷新：ValueNotifier + ListenableBuilder'),
        Row(
          children: <Widget>[
            Text('局部点赞数：', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(width: 8),
            // 当 `_likes.value++` 触发时，只有这个 ListenableBuilder 内部的 Text 会重建，
            // 外层整个 Lesson04State 的 build() 完全不会执行！适合高频局部刷新（如倒计时、点赞动画、播放进度）。
            ListenableBuilder(
              listenable: _likes,
              // child 参数用于传入“与状态无关的静态子树”，每次局部重绘时直接透传复用，避免重复创建。
              child: Icon(Icons.favorite, size: 18, color: scheme.primary),
              builder: (BuildContext context, Widget? staticIcon) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ?staticIcon,
                    const SizedBox(width: 4),
                    Text(
                      '${_likes.value}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            const Spacer(),
            // 触发端甚至不需要包裹在 ListenableBuilder 里，直接修改 `.value` 即可广播通知。
            FilledButton.tonalIcon(
              onPressed: () => _likes.value++,
              icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
              label: const Text('点个赞'),
            ),
          ],
        ),

        const SectionTitle('4. 受控组件（Controlled Widgets）：开关与滑块'),
        // Flutter 的表单控件大多是“受控组件”：自身不私藏业务值，显示什么完全取决于父级传入的 value，
        // 用户操作时通过 onChanged 回调请求父级更新状态。
        SwitchListTile(
          value: _enabled,
          onChanged: (bool value) => setState(() => _enabled = value),
          title: const Text('接收系统告警推送'),
          subtitle: Text(_enabled ? '当前状态：已开启' : '当前状态：已关闭'),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _progress,
          // onChanged 在手指滑动期间每帧高频回调，仅做内存状态更新以驱动滑块跟随手指。
          onChanged: (double value) => setState(() => _progress = value),
          // onChangeEnd 在手指抬起时仅回调一次，适合在此发起落库或后端接口调用（防抖思想）。
          onChangeEnd: (double value) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text('滑动结束，提交进度：${(value * 100).round()}%')),
              );
          },
        ),
        Text('当前实时进度：${(_progress * 100).round()}%'),

        const NoteBox(
          '架构选型建议（克制过度设计）：\n'
          '1. 页面私有 UI 状态（开关展开、Tab 切换、当前页计数）→ 直接用 `StatefulWidget + setState`；\n'
          '2. 单页面内高频局部变动 → `ValueNotifier + ListenableBuilder`；\n'
          '3. 跨页面/全局领域状态（登录态、购物车、权限配置）→ 先掌握原生 `ChangeNotifier`（见第 8 课），'
          '进入中大型生产项目再引入 `Riverpod` 或 `Bloc`（类似引入分层 IoC + 状态容器）。',
          icon: Icons.help_outline,
        ),
        const NoteBox(
          '动手练习：新增一个“一键重置”按钮，点击后在**同一个** `setState` 块内把 `_count` 归零、`_progress` 设为 `0.0`，'
          '同时将 `_likes.value` 也归零，观察整页状态与局部状态如何协同复位。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

// 无状态纯展示子组件（只依赖入参 value）。
class _CounterDisplay extends StatelessWidget {
  const _CounterDisplay({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$value',
      style: Theme.of(context).textTheme.headlineMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

// 无状态纯事件触发子组件（只向上抛出 VoidCallback 事件）。
class _CounterButton extends StatelessWidget {
  const _CounterButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: onTap, iconSize: 34, icon: Icon(icon));
  }
}
