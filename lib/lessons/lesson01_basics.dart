import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 1 课：认识 Widget 与声明式 UI 渲染原理。
///
/// 【核心架构心智（Java 工程师必读）】：
/// 1. **Widget 不是真正的屏幕像素控件，而是轻量的“不可变配置蓝图”（类似 POJO / DTO）**。
///    Flutter 底层维护着三棵树：
///    - **Widget Tree**（配置树）：开发者每次 `build()` 返回的对象树，创建和销毁极快。
///    - **Element Tree**（实例/上下文树）：常驻内存的中间管家，负责对比新旧 Widget（Diff）并决定是否复用。
///    - **RenderObject Tree**（渲染树）：真正负责排版计算与 GPU 绘制的重对象，只有在配置变化时才局部更新。
/// 2. **`const` 构造函数的性能意义**：
///    标记为 `const` 的 Widget 会在编译期驻留常量池（类似 JVM 字符串常量池 String Pool），
///    页面重绘时直接跳过该子树的对象分配与 Diff 比对。
class Lesson01Basics extends StatelessWidget {
  /// 创建第 1 课页面 [Lesson01Basics]。
  const Lesson01Basics({super.key});

  @override
  Widget build(BuildContext context) {
    // 从主题上下文中读取排版样式与配色方案，避免硬编码色值，天然兼容深色模式切换。
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return LessonScaffold(
      title: '01 认识 Widget',
      intro:
          'Flutter 没有 XML / HTML 模板文件，UI 结构完全用类型安全的 Dart 代码声明。'
          '理解 Widget = 不可变配置蓝图，是掌握 Flutter 的第一步。',
      children: <Widget>[
        const SectionTitle('1. Text —— 文本渲染与溢出截断'),
        Text('默认样式的正文 Text', style: textTheme.bodyLarge),
        Text(
          '基于主题样式派生（copyWith 类似不可变对象的克隆修改）',
          style: textTheme.titleLarge?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // maxLines 限制最大行数，overflow 指定超出边界时的截断策略（ellipsis 为省略号 `...`）。
        const Text(
          '这是一段用于演示边界保护的超长文本。真实业务中后端返回的商品标题或用户昵称长度不可控，'
          '务必养成设置 maxLines 与 TextOverflow.ellipsis 的防御性编程习惯。',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SectionTitle('2. Icon —— 矢量字体图标'),
        // Wrap 流式布局：当水平剩余宽度不足时自动折行，比固定单行的 Row 更能适应小屏与大字号模式。
        Wrap(
          spacing: 18,
          runSpacing: 14,
          children: <Widget>[
            const Icon(Icons.home, size: 30),
            Icon(Icons.search, size: 30, color: scheme.primary),
            const Icon(Icons.favorite, size: 30, color: Colors.pink),
            const Icon(Icons.settings, size: 30, color: Colors.blueGrey),
            Icon(Icons.star, size: 30, color: Colors.amber.shade700),
            const Icon(Icons.notifications_active, size: 30),
          ],
        ),

        const SectionTitle('3. Button —— Material 3 按钮语义层级'),
        // Material 3 按视觉权重从高到低定义了五种标准按钮：
        // FilledButton > ElevatedButton > OutlinedButton > TextButton / IconButton。
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton(
              // 将匿名函数（Lambda）传给 onPressed；若传入 `null`，按钮会自动进入不可点击的禁用态（Disabled）。
              onPressed: () =>
                  _showSnack(context, 'FilledButton：主操作（如“立即购买 / 提交”）'),
              child: const Text('FilledButton'),
            ),
            ElevatedButton(
              onPressed: () => _showSnack(context, 'ElevatedButton：带海拔阴影的强调按钮'),
              child: const Text('ElevatedButton'),
            ),
            OutlinedButton(
              onPressed: () =>
                  _showSnack(context, 'OutlinedButton：次要操作（如“查看详情”）'),
              child: const Text('OutlinedButton'),
            ),
            TextButton(
              onPressed: () => _showSnack(context, 'TextButton：低权重操作（如弹窗“取消”）'),
              child: const Text('TextButton'),
            ),
            IconButton(
              tooltip: '收藏',
              onPressed: () => _showSnack(context, 'IconButton：纯图标操作按钮'),
              icon: const Icon(Icons.favorite_border),
            ),
          ],
        ),

        const SectionTitle('4. Container —— 多功能装饰盒模型'),
        // Container 本质是一个组合便利类（Facade），内部按需组装了 Padding、DecoratedBox、ConstrainedBox、Margin 等原子组件。
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
            boxShadow: <BoxShadow>[
              BoxShadow(
                // 注意：旧版 `withOpacity()` 在广色域下存在精度损失已弃用，Flutter 3.27+ 统一使用 `withValues(alpha: ...)`。
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            'Container 支持内边距（padding）、外边距（margin）以及 BoxDecoration（背景色、圆角、边框、阴影、渐变）。',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 嵌套盒模型演示：外层负责外边距与描边边框，内层负责填充色块。
        Center(
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.primary),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('组合嵌套：外框描边 + 内核填充'),
            ),
          ),
        ),

        const NoteBox(
          '命令式 vs 声明式思维转换：\n'
          '· 命令式（早期 Android XML / Swing / jQuery）：先拿到控件引用 `button.setText("已提交")`，手动修改控件属性。\n'
          '· 声明式（Flutter / React）：`build()` 是一个无副作用的映射函数 `UI = f(State)`。想要界面改变，只需修改状态数据并触发重绘，绝不手动持有和修改 Widget 属性。',
        ),
        const NoteBox(
          '动手练习：\n'
          '1. 将任意一个按钮的 `onPressed` 改为 `null`，保存观察 Flutter 如何自动渲染禁用态。\n'
          '2. 给上方最内层的 Container 增加 `gradient: LinearGradient(...)` 体验渐变背景。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }

  // 【Dart 语法糖 —— 级联运算符 `..`（Cascade Notation）】：
  // 即使 `hideCurrentSnackBar()` 返回 `void`，使用 `..` 仍可继续在同一个 `ScaffoldMessengerState` 实例上链式调用下一个方法，
  // 等价于先存临时变量 `final messenger = ScaffoldMessenger.of(context);` 再连续调用两次方法。
  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }
}
