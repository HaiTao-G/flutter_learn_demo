import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 2 课】布局
///
/// 布局是初学者最容易卡住的地方。记住两个关键问题：
///   ① 横着排还是竖着排？  → Row（横）/ Column（竖）
///   ② 多余的空间怎么分？  → mainAxisAlignment / Expanded
///
/// 另外还有两个"万能工具"：
///   SizedBox  用来撑开固定尺寸或留白
///   Stack     用来做层叠（比如头像右下角挂个小徽章）
///
/// 这一课是可以动手改的：上面切换对齐方式，下面的方块会立刻跟着动。
class Lesson02Layout extends StatefulWidget {
  const Lesson02Layout({super.key});

  @override
  State<Lesson02Layout> createState() => _Lesson02LayoutState();
}

class _Lesson02LayoutState extends State<Lesson02Layout> {
  // 带下划线的字段是"会变化的数据"，也就是状态。
  // 改变它时必须调用 setState()，否则界面不会更新（第 4 课细讲）。
  MainAxisAlignment _mainAxis = MainAxisAlignment.start;

  /// 把选项做成一个 Map，这样切换按钮和实际值永远对得上
  static const Map<String, MainAxisAlignment> _axisOptions =
      <String, MainAxisAlignment>{
    'start': MainAxisAlignment.start,
    'center': MainAxisAlignment.center,
    'end': MainAxisAlignment.end,
    'spaceBetween': MainAxisAlignment.spaceBetween,
    'spaceAround': MainAxisAlignment.spaceAround,
    'spaceEvenly': MainAxisAlignment.spaceEvenly,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '02 布局 Row / Column / Stack',
      intro: 'Row 管横排，Column 管竖排，mainAxisAlignment 管"主轴方向怎么分空间"。'
          '点下面的按钮切换对齐方式，观察三个方块的位置变化 —— 这是理解布局最快的方式。',
      children: [
        const SectionTitle('1. Row 横排：切换 mainAxisAlignment'),
        // Wrap 让这排切换按钮自己换行，屏幕窄也不会溢出
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _axisOptions.entries.map((MapEntry<String, MainAxisAlignment> entry) {
            return ChoiceChip(
              label: Text(entry.key),
              selected: _mainAxis == entry.value,
              // setState 会触发 build() 重新执行，界面就更新了
              onSelected: (_) => setState(() => _mainAxis = entry.value),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Container(
          height: 72,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: _mainAxis,
            // crossAxisAlignment 管"另一根轴"，Row 里就是垂直方向
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _box('A', scheme.primary),
              _box('B', scheme.tertiary),
              _box('C', scheme.secondary),
            ],
          ),
        ),

        const SectionTitle('2. Expanded 抢占剩余空间'),
        // 固定高度 + Column，用来看清楚"剩余空间"是怎么被吃掉的
        SizedBox(
          height: 170,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 44,
                color: scheme.primaryContainer,
                alignment: Alignment.center,
                child: const Text('固定高度 44'),
              ),
              // Expanded 会拿走"减去固定高度之后"剩下的所有空间
              Expanded(
                child: Container(
                  color: scheme.tertiaryContainer,
                  alignment: Alignment.center,
                  child: const Text('Expanded：剩下的空间都归我'),
                ),
              ),
              Container(
                height: 44,
                color: scheme.secondaryContainer,
                alignment: Alignment.center,
                child: const Text('固定高度 44'),
              ),
            ],
          ),
        ),
        const NoteBox(
          'Row / Column 里如果子组件太多，屏幕放不下就会报 "RenderFlex overflowed" 黄黑条纹错误。'
          '解决办法有四种：外面套 SingleChildScrollView、换用 Wrap/ListView、给子组件加 Expanded、'
          '或者用 Flexible 让它可伸可缩。这是新手最常遇到的报错，记住这几个关键词就够了。',
        ),

        const SectionTitle('3. Stack 层叠布局'),
        Center(
          child: Stack(
            // 允许子组件画到父容器边界之外，徽章才能"压"在头像边缘上
            clipBehavior: Clip.none,
            children: <Widget>[
              CircleAvatar(
                radius: 38,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.person, size: 42, color: scheme.onPrimaryContainer),
              ),
              // Positioned 可以把子组件钉在 Stack 的某个角落
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 3),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SectionTitle('4. SizedBox 与 Padding'),
        // 同样是"留白"，两种写法：SizedBox 更轻量，Padding 语义更清楚
        Row(
          children: <Widget>[
            const Text('左'),
            const SizedBox(width: 24), // 纯粹撑出一段水平空隙
            const Text('中'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                color: scheme.primaryContainer,
                child: const Text('右'),
              ),
            ),
          ],
        ),
        const NoteBox(
          '经验法则：只做间距用 SizedBox；需要给子组件加内边距用 Padding；'
          '要给单个组件加背景/圆角/边框就用 Container。三者能互相替代，但用对了读代码的人会感谢你。',
        ),
        const NoteBox(
          '动手练习：把这个文件里 Row 的 crossAxisAlignment 改成 CrossAxisAlignment.stretch，'
          '再改成 end，看看三个方块怎么变。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }

  /// 造一个彩色小方块，纯工具方法
  Widget _box(String label, Color color) {
    return Container(
      width: 56,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
