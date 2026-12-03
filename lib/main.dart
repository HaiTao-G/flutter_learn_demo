import 'package:material_ui/material_ui.dart';

import 'lessons/lesson01_basics.dart';
import 'lessons/lesson02_layout.dart';
import 'lessons/lesson03_lists.dart';
import 'lessons/lesson04_state.dart';
import 'lessons/lesson05_forms.dart';
import 'lessons/lesson06_navigation.dart';
import 'lessons/lesson07_async.dart';
import 'lessons/lesson08_todo_app.dart';
import 'models/lesson.dart';

/// 应用程序启动入口。
///
/// 【Java 视角对照】：
/// 等价于 Spring Boot 的 `public static void main(String[] args) { SpringApplication.run(...); }`。
/// [runApp] 会初始化 Flutter 引擎绑定（WidgetsFlutterBinding），并将传入的根组件挂载到屏幕上。
void main() {
  runApp(const LearnApp());
}

/// 应用根组件，负责配置全局主题（[ThemeData]）、深浅色模式及初始路由首页。
///
/// 【核心概念】：
/// - [StatelessWidget] 表示**无内部可变状态**的组件，字段全部为 `final`，类似无状态的纯渲染模板。
/// - 构造函数中的 `{super.key}` 用于向父类传递节点标识（[Key]），帮助框架在组件树局部更新时精确复用节点。
class LearnApp extends StatelessWidget {
  /// 创建根应用组件 [LearnApp]。
  const LearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp 是 Material Design 风格应用的顶层容器，内置了路由栈（Navigator）、
    // 主题下发（Theme）、国际化（Localizations）等基础设施。
    return MaterialApp(
      title: 'Flutter 入门 Demo',
      // 关闭右上角的红色 DEBUG 横幅（仅影响视觉显示，不影响调试断点与热重载）。
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Material 3 色彩系统：只需指定一个种子色（seedColor），算法会自动推导出主色、次色、容器色、错色等完整色板。
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.dark,
        ),
      ),
      // 跟随操作系统系统的深色 / 浅色模式自动切换。
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

/// 全局只读课程注册表（数据驱动视图）。
///
/// 命名习惯：Flutter 社区常用前缀 `k` 表示全局常量或只读配置（如 `kLessons`）。
/// 新增课程时只需在此列表追加一条 [Lesson] 配置，[HomePage] 会自动渲染对应入口卡片，符合开闭原则（OCP）。
final List<Lesson> kLessons = List<Lesson>.unmodifiable(<Lesson>[
  Lesson(
    code: '01',
    title: '认识 Widget',
    subtitle: 'Text · Icon · 按钮 · Container，声明式 UI 核心心智',
    icon: Icons.widgets_outlined,
    builder: (BuildContext context) => const Lesson01Basics(),
  ),
  Lesson(
    code: '02',
    title: '布局 Row / Column / Stack',
    subtitle: '约束传递法则、主轴/交叉轴对齐、弹性空间与层叠定位',
    icon: Icons.dashboard_outlined,
    builder: (BuildContext context) => const Lesson02Layout(),
  ),
  Lesson(
    code: '03',
    title: '列表 ListView',
    subtitle: '视口按需懒加载 · 下拉刷新 · 唯一 Key 与滑动删除 · 嵌套列表',
    icon: Icons.list_alt_outlined,
    builder: (BuildContext context) => const Lesson03Lists(),
  ),
  Lesson(
    code: '04',
    title: '状态 State 与 setState',
    subtitle: 'UI = f(State) 响应式原理 · 状态提升 · ValueNotifier 局部刷新',
    icon: Icons.refresh_outlined,
    builder: (BuildContext context) => const Lesson04State(),
  ),
  Lesson(
    code: '05',
    title: '表单 Form 与校验',
    subtitle: 'GlobalKey 状态访问 · TextEditingController 生命周期 · 组合校验',
    icon: Icons.edit_note_outlined,
    builder: (BuildContext context) => const Lesson05Forms(),
  ),
  Lesson(
    code: '06',
    title: '页面跳转 Navigator',
    subtitle: '路由栈 push / pop · 构造传参 · Future 异步回传 · 弹窗与底栏',
    icon: Icons.swap_horiz_outlined,
    builder: (BuildContext context) => const Lesson06Navigation(),
  ),
  Lesson(
    code: '07',
    title: '异步 Future 与网络',
    subtitle: '单线程事件循环 · FutureBuilder 三态处理 · 广播流 StreamBuilder',
    icon: Icons.cloud_download_outlined,
    builder: (BuildContext context) => const Lesson07Async(),
  ),
  Lesson(
    code: '08',
    title: '综合实战：待办清单',
    subtitle: '不可变实体 + ChangeNotifier 仓库层 + 视图层解耦实战',
    icon: Icons.task_alt_outlined,
    builder: (BuildContext context) => const Lesson08TodoApp(),
  ),
]);

/// 应用首页，按序展示导读说明与 8 节互动课程入口。
class HomePage extends StatelessWidget {
  /// 创建首页组件 [HomePage]。
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // 【Java 视角理解 BuildContext】：
    // context 是当前组件在组件树中的节点句柄（底层其实就是 Element 对象）。
    // `Theme.of(context)` 会沿着组件树向上查找最近的 Theme 配置，很像在层级化的 Spring ApplicationContext 中查找父容器 Bean。
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter 入门 8 课')),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        // 总条目数 = 1 张顶部导读卡片 + 课程列表长度。
        itemCount: kLessons.length + 1,
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return _IntroCard(theme: theme);
          }

          final Lesson lesson = kLessons[index - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            // 裁剪水波纹点击动效，使其严格贴合 Card 圆角边界。
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  lesson.code,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              title: Text(
                lesson.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(lesson.subtitle),
              ),
              trailing: Icon(lesson.icon, color: theme.colorScheme.primary),
              onTap: () {
                // 向最近的 Navigator 路由栈压入新页面路由。
                Navigator.of(
                  context,
                ).push<void>(MaterialPageRoute<void>(builder: lesson.builder));
              },
            ),
          );
        },
      ),
    );
  }
}

// 【Dart 访问控制说明】：
// Dart 没有 `public` / `protected` / `private` 关键字！
// 标识符以 `_` 开头（如 `_IntroCard`）即表示**库级私有（Library-private，通常即当前 .dart 文件内可见）**；
// 不带 `_` 则默认对外公开。
class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '给后端工程师的食用指南',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '1. 从 01 按序体验，每节课都是可交互的活体示例。\n'
            '2. 对照阅读 lib/lessons/ 下的源码注释（已补充与 Java 体系的心智映射）。\n'
            '3. 尝试修改代码并保存（Ctrl+S），利用 Hot Reload（毫秒级热重载，类似无损状态的 JRebel）即时观察 UI 变化。',
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.7,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
