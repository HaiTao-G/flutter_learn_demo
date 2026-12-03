import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 2 课：线性布局（[Row] / [Column]）、弹性空间（[Expanded]）与层叠布局（[Stack]）。
///
/// 【Flutter 布局第一性原理（记住这三句话可解 99% 排版报错）】：
/// 1. **Constraints go down（父向子传递尺寸约束）**：父节点告诉子节点宽高最大/最小允许多少（`BoxConstraints`）。
/// 2. **Sizes go up（子向父汇报实际尺寸）**：子节点在约束范围内算出自己的宽高，汇报给父节点。
/// 3. **Parent sets position（父节点决定子节点坐标）**：子节点不知道自己在屏幕哪儿，摆放偏移量由父节点决定。
class Lesson02Layout extends StatefulWidget {
  /// 创建第 2 课页面 [Lesson02Layout]。
  const Lesson02Layout({super.key});

  @override
  State<Lesson02Layout> createState() => _Lesson02LayoutState();
}

class _Lesson02LayoutState extends State<Lesson02Layout> {
  // 当前选中的水平主轴对齐策略（可变状态，修改后需通过 setState 通知框架重建）。
  MainAxisAlignment _mainAxis = MainAxisAlignment.start;

  // Dart 的 Map 字面量同样支持 `const` 编译期不可变映射，相当于 Java 的 `Map.of(...)`。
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
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '02 布局 Row / Column / Stack',
      intro:
          'Row 沿水平主轴排列，Column 沿垂直主轴排列（类似前端 Flexbox）。'
          '点击下方标签实时切换主轴空间分配策略，直观观察盒模型排布变化。',
      children: <Widget>[
        const SectionTitle('1. Row 水平布局：主轴对齐（mainAxisAlignment）'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _axisOptions.entries.map((
            MapEntry<String, MainAxisAlignment> entry,
          ) {
            return ChoiceChip(
              label: Text(entry.key),
              selected: _mainAxis == entry.value,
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
            // 主轴（Main Axis）：Row 的主轴是水平方向，决定剩余水平空间如何分配。
            mainAxisAlignment: _mainAxis,
            // 交叉轴（Cross Axis）：Row 的交叉轴是垂直方向，center 表示垂直居中对齐。
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _ColorBox(label: 'A', color: scheme.primary),
              _ColorBox(label: 'B', color: scheme.tertiary),
              _ColorBox(label: 'C', color: scheme.secondary),
            ],
          ),
        ),

        const SectionTitle('2. Expanded —— 按权重瓜分主轴剩余空间'),
        // 外层 SizedBox 提供确定的 170px 高度约束，使内部 Column 有明确的“剩余空间”可分配。
        SizedBox(
          height: 170,
          child: Column(
            // CrossAxisAlignment.stretch 强制所有子组件在交叉轴（水平方向）撑满父容器宽度。
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 44,
                color: scheme.primaryContainer,
                alignment: Alignment.center,
                child: const Text('固定高度 44px（先按原尺寸分配）'),
              ),
              // Expanded 默认 flex = 1：在扣除所有固定尺寸兄弟节点后，按 flex 比例占满剩余空间。
              // 若有两个 Expanded（flex 分别为 1 和 2），则按 1:2 瓜分剩余高度。
              Expanded(
                child: Container(
                  color: scheme.tertiaryContainer,
                  alignment: Alignment.center,
                  child: const Text('Expanded(flex: 1)：自动占满剩余高度'),
                ),
              ),
              Container(
                height: 44,
                color: scheme.secondaryContainer,
                alignment: Alignment.center,
                child: const Text('固定高度 44px（先按原尺寸分配）'),
              ),
            ],
          ),
        ),
        const NoteBox(
          '经典报错排查 —— "RenderFlex overflowed by XX pixels"（黄黑警戒条纹）：\n'
          '原因：Row / Column 内子组件总宽高超出了父级约束上限。\n'
          '四种标准解法：① 给可变长子组件套 Expanded / Flexible；② 换用自动折行的 Wrap；'
          '③ 外层包裹 SingleChildScrollView；④ 直接改用可滚动的 ListView。',
        ),

        const SectionTitle('3. Stack + Positioned —— Z 轴层叠与绝对定位'),
        Center(
          child: Stack(
            // 默认会裁剪超出边界的子组件；设为 Clip.none 允许角标突破头像外边缘显示。
            clipBehavior: Clip.none,
            children: <Widget>[
              CircleAvatar(
                radius: 38,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 42,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              // Positioned 仅允许作为 Stack 的直接子节点，用于指定距四边的偏移锚点。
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

        const SectionTitle('4. SizedBox 与 Padding 的职责边界'),
        Row(
          children: <Widget>[
            const Text('左'),
            // SizedBox 只做纯尺寸占位，比空 Container 少了装饰与多重嵌套开销，且支持 const。
            const SizedBox(width: 24),
            const Text('中'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                color: scheme.primaryContainer,
                child: const Text('右'),
              ),
            ),
          ],
        ),
        const NoteBox(
          '工程最佳实践：\n'
          '· 纯组件间距优先用 `const SizedBox(width/height: ...)`；\n'
          '· 纯内边距优先用 `Padding`；\n'
          '· 只有同时需要背景色、圆角、边框等装饰时才使用 `Container`。',
        ),
        const NoteBox(
          '动手练习：将上方第 1 节 Row 的 `crossAxisAlignment` 依次改为 `CrossAxisAlignment.stretch` '
          '与 `CrossAxisAlignment.end`，热重载观察交叉轴约束如何影响子方块高度与位置。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

// 【为什么抽成独立 Widget 类而不是写 `_buildBox()` 私有方法？】
// 1. 独立的小 StatelessWidget 拥有自己独立的 Element 节点，局部更新和树比对粒度更细；
// 2. 支持 `const` 构造函数，且能在 Flutter DevTools 的 Widget Inspector 树中清晰看到组件名 `_ColorBox`。
class _ColorBox extends StatelessWidget {
  const _ColorBox({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
