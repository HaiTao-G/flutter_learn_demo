import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 4 课】状态与 setState
///
/// 前面三课写的都是 StatelessWidget（无状态组件）：数据给定之后界面就不变了。
/// 但只要界面需要"变了之后自己更新"，就轮到 StatefulWidget 出场。
///
/// 一个 StatefulWidget 由两部分组成：
///   StatefulWidget 类本身：配置信息，创建后不可变
///   State 类：存放会变化的数据，以及 build() 方法
///
/// 更新的公式只有一条：
///     改数据  →  用 setState 包起来  →  框架重新调用 build()
///
/// 另外这一课还展示了两种"进阶一点"的状态方案，最后会讲怎么选。
class Lesson04State extends StatefulWidget {
  const Lesson04State({super.key});

  @override
  State<Lesson04State> createState() => _Lesson04StateState();
}

class _Lesson04StateState extends State<Lesson04State> {
  /// 状态一：计数器
  int _count = 0;

  /// 状态二：点赞数。
  /// ValueNotifier 是一个"能被监听的盒子"，改变它的 value 会自动通知监听者。
  final ValueNotifier<int> _likes = ValueNotifier<int>(0);

  /// 状态三：开关
  bool _enabled = true;

  /// 状态四：进度条
  double _progress = 0.3;

  @override
  void dispose() {
    // ValueNotifier 内部是 ChangeNotifier，用完必须释放，否则会内存泄漏。
    // 规律：凡是自己 new 出来的、带 dispose() 的对象，都要在这里顺手关掉。
    _likes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '04 状态 State 与 setState',
      intro: '界面 = f(数据)。数据变了，让框架重新执行一遍 build()，界面自然就更新了。'
          'setState 就是那个"通知框架"的动作。',
      children: [
        const SectionTitle('1. 最小可用例子：计数器'),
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
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  OutlinedButton.icon(
                    // setState 接收一个函数，在函数里改数据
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
          '注意：直接写 _count++ 而不套 setState，数字会变但界面不会更新。'
          '因为 Flutter 根本不知道"数据变了"这件事 —— 只有 setState 才会触发重新构建。',
        ),

        const SectionTitle('2. 状态提升：让两个子组件共享数据'),
        // 状态放在父组件里，通过构造参数往下传，通过回调函数往上通知。
        // 这套"父有状态、子纯展示"的模式是 Flutter 里最基础也最常用的结构。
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
          '_CounterDisplay 和 _CounterButton 自己都不存数据，'
          '它们只是"显示"和"通知"的角色，数据统一由父组件管理。这样数据只有一个来源，不容易出 bug。',
        ),

        const SectionTitle('3. 局部刷新：ValueNotifier + ListenableBuilder'),
        Row(
          children: <Widget>[
            Text('点赞：', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(width: 8),
            // ListenableBuilder 只重建自己内部这一小块，性能更好，
            // 也不会像 setState 那样把整个页面都重刷一遍。
            ListenableBuilder(
              listenable: _likes,
              builder: (BuildContext context, Widget? child) {
                return Text(
                  '${_likes.value}',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: scheme.primary, fontWeight: FontWeight.bold),
                );
              },
            ),
            const SizedBox(width: 12),
            // child 参数可以传"不会变的部分"，避免每次重建都重新创建
            ListenableBuilder(
              listenable: _likes,
              builder: (BuildContext context, Widget? child) {
                return FilledButton.tonalIcon(
                  onPressed: () => _likes.value++,
                  icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                  label: const Text('点个赞'),
                );
              },
            ),
          ],
        ),

        const SectionTitle('4. 其他常见控件也自带状态'),
        SwitchListTile(
          value: _enabled,
          onChanged: (bool value) => setState(() => _enabled = value),
          title: const Text('接收推送通知'),
          subtitle: Text(_enabled ? '已开启' : '已关闭'),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _progress,
          // onChanged 在拖动过程中会疯狂触发，所以这里只是赋值
          onChanged: (double value) => setState(() => _progress = value),
          // onChangeEnd 在松手时触发一次，适合在这里发网络请求或保存
          onChangeEnd: (double value) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text('松手了，当前进度 ${(value * 100).round()}%')),
              );
          },
        ),
        Text('当前进度：${(_progress * 100).round()}%'),

        const NoteBox(
          '怎么选状态方案？\n'
          '· 数据只在当前页面用 → setState，简单直接，90% 的场景够用\n'
          '· 想让某个小部件单独刷新 → ValueNotifier + ListenableBuilder\n'
          '· 多个页面共享同一份数据 → 用 ChangeNotifier 提到上层，'
          '或者上状态管理库（Provider / Riverpod / Bloc）\n'
          '新手先把 setState 用熟，不用急着上框架。',
          icon: Icons.help_outline,
        ),
        const NoteBox(
          '动手练习：再放一个按钮，点击后把 _count 归零，并同时把 _progress 也设成 0。'
          '注意两个改动要写在同一个 setState 里。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

/// 纯展示组件：只负责把传进来的数字画出来
class _CounterDisplay extends StatelessWidget {
  const _CounterDisplay({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$value',
      style: Theme.of(context)
          .textTheme
          .headlineMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

/// 纯交互组件：自己不知道数据是什么，只负责"被点了就告诉爸爸"
class _CounterButton extends StatelessWidget {
  const _CounterButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      iconSize: 34,
      icon: Icon(icon),
    );
  }
}
