import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../widgets/lesson_scaffold.dart';

/// 第 7 课：Dart 并发模型、异步编程（[Future] / [Stream]）与网络状态渲染。
///
/// 【Java 工程师最需关注的底层差异 —— 单线程事件循环（Event Loop）与 Isolate】：
/// 1. **没有共享内存多线程锁竞争**：
///    Dart 代码默认运行在主 **Isolate** 的单线程事件循环中（非常像 Netty 的单 `EventLoop` 或 Node.js）。
///    在同一个 Isolate 内修改变量**永远不需要** `synchronized`、`ReentrantLock` 或 `volatile`！
/// 2. **`async` / `await` 是非阻塞协程挂起，不是开新线程**：
///    遇到网络 I/O 时挂起当前函数并立刻释放事件循环去渲染 UI 帧（保证 60/120fps 不掉帧），I/O 完成后将回调排入事件队列恢复执行。
///    *注意：如果遇到超大 JSON 反序列化或加解密等纯 CPU 密集计算，需调用 `await Isolate.run(() => heavyWork())` 派发到独立内存空间的后台 Isolate 执行。*
/// 3. **核心抽象映射**：
///    - `Future<T>` ≈ Java `CompletableFuture<T>` / Reactor `Mono<T>`（单次异步结果）；
///    - `Stream<T>` ≈ Java Flow / Project Reactor `Flux<T>`（持续推送的异步事件流，如 WebSocket、SSE、传感器数据）。
class Lesson07Async extends StatefulWidget {
  /// 创建第 7 课页面 [Lesson07Async]。
  const Lesson07Async({super.key});

  @override
  State<Lesson07Async> createState() => _Lesson07AsyncState();
}

class _Lesson07AsyncState extends State<Lesson07Async> {
  // `late` 表示延迟初始化非空字段（由开发者保证在首次读取前——即 initState 中——完成赋值）。
  late Future<List<_Post>> _postsFuture;

  bool _shouldFail = false;

  // 【关键细节】：使用 `.broadcast()` 创建多播流（Broadcast Stream）。
  // 默认的 `StreamController()` 是单订阅流（Single-subscription），一旦热重载或子树重建导致二次订阅就会抛 `Bad state: Stream has already been listened to`。
  final StreamController<int> _ticker = StreamController<int>.broadcast();
  Timer? _timer;
  int _tick = 0;
  bool _timerRunning = false;

  @override
  void initState() {
    super.initState();
    // 【头号避坑指南】：Future 实例必须在 initState() 或事件回调中创建并缓存到字段 `_postsFuture`！
    // 绝不能在 build() 里直接写 `FutureBuilder(future: _FakeApi.fetchPosts(...))`，
    // 否则每次父组件或本组件任意 setState 重绘都会重新发起一次网络请求（接口风暴）！
    _postsFuture = _FakeApi.fetchPosts(shouldFail: _shouldFail);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ticker.close();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _postsFuture = _FakeApi.fetchPosts(shouldFail: _shouldFail);
    });
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      _timer = null;
      setState(() => _timerRunning = false);
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      _tick++;
      if (!_ticker.isClosed) {
        _ticker.add(_tick);
      }
    });
    setState(() => _timerRunning = true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return LessonScaffold(
      title: '07 异步 Future 与网络请求',
      intro:
          '移动端网络环境复杂（弱网、断网、超时），任何异步视图都必须完整覆盖 Loading（加载态）、'
          'Error（异常重试态）与 Empty/Data（空数据/正常态）三种分支。',
      children: <Widget>[
        const SectionTitle('1. FutureBuilder —— 单次异步请求三态渲染'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FutureBuilder<List<_Post>>(
            future: _postsFuture,
            builder: (BuildContext context, AsyncSnapshot<List<_Post>> snapshot) {
              // 状态 1：请求尚未完成（waiting）。
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              // 状态 2：Future 以异常结束（相当于 CompletableFuture 走了 exceptionally 分支）。
              if (snapshot.hasError) {
                return Column(
                  children: <Widget>[
                    Icon(
                      Icons.cloud_off,
                      size: 42,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 10),
                    Text('请求异常：${snapshot.error}'),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: _reload,
                      child: const Text('点击重试'),
                    ),
                  ],
                );
              }

              // 状态 3：正常返回数据（仍需防御空列表场景）。
              final List<_Post> posts = snapshot.data ?? const <_Post>[];
              if (posts.isEmpty) {
                return const Text('暂无文章数据');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: posts.map((_Post post) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text('${post.id}')),
                    title: Text(post.title),
                    subtitle: Text('作者：${post.author}'),
                  );
                }).toList(),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        SwitchListTile(
          value: _shouldFail,
          onChanged: (bool value) => setState(() => _shouldFail = value),
          title: const Text('注入故障（模拟网关 504 超时）'),
          subtitle: const Text('开启后点击下方“重新请求”，验证异常兜底视图'),
          contentPadding: EdgeInsets.zero,
        ),
        FilledButton.icon(
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
          label: const Text('重新请求接口'),
        ),

        const SectionTitle('2. StreamBuilder —— 持续事件流订阅（类比 WebSocket / SSE）'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: <Widget>[
              StreamBuilder<int>(
                stream: _ticker.stream,
                initialData: _tick,
                builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
                  return Text(
                    '已持续接收推送：${snapshot.data} 秒',
                    style: theme.textTheme.titleMedium,
                  );
                },
              ),
              const Spacer(),
              FilledButton.tonal(
                onPressed: _toggleTimer,
                child: Text(_timerRunning ? '暂停推送' : '开始推送'),
              ),
            ],
          ),
        ),

        const SectionTitle('3. 生产级网络层架构建议'),
        const NoteBox(
          '真实工程中如何对接你的 Spring Boot 后端？\n'
          '1. **HTTP 客户端选型**：简单请求可用官方 `http` 包；企业级项目主流选 `dio`（内置拦截器 Interceptor，可像 Spring `HandlerInterceptor` / OkHttp Interceptor 一样统一注入 JWT Header、打印日志、处理 401 刷新 Token）。\n'
          '2. **JSON 序列化**：Flutter 禁用运行时反射（`dart:mirrors`）以保障 AOT 编译机器码的高性能与小包体积！JSON 转 DTO 一般手写工厂构造 `Post.fromJson(Map<String, dynamic> json)`，或使用编译期注解生成工具 `json_serializable` / `freezed`（类似 MapStruct 编译期生成代码）。',
          icon: Icons.architecture_outlined,
        ),
        const NoteBox(
          '动手练习：在下方 `_FakeApi.fetchPosts` 返回列表里新增一条数据，并尝试增加一个 `Map<String, dynamic>` '
          '到 `_Post.fromJson` 的工厂构造函数，体验无反射 DTO 解析。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

// 文章 DTO（不可变数据传输对象）。
class _Post {
  const _Post({required this.id, required this.title, required this.author});

  final int id;
  final String title;
  final String author;
}

// 模拟远程 REST API 客户端层（Repository / ApiClient）。
class _FakeApi {
  static Future<List<_Post>> fetchPosts({required bool shouldFail}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    if (shouldFail) {
      throw TimeoutException('Gateway Timeout (504): 上游服务响应超时');
    }

    return const <_Post>[
      _Post(id: 1, title: '从 JVM 多线程到 Dart 单线程事件循环', author: '架构笔记'),
      _Post(id: 2, title: '为什么 Flutter 禁用运行时反射而偏爱代码生成', author: '架构笔记'),
      _Post(id: 3, title: 'FutureBuilder 缓存不当引发的重复请求血案', author: '架构笔记'),
    ];
  }
}
