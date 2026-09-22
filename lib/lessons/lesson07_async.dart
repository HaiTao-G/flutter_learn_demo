import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/lesson_scaffold.dart';

/// 【第 7 课】异步与网络请求
///
/// App 里几乎所有"慢"的操作都是异步的：读文件、请求接口、等用户输入。
/// Dart 用 Future 表示"一个以后才会有结果的值"，用 async/await 写出看起来同步的代码。
///
/// 界面上要处理异步结果，最省事的是 FutureBuilder —— 它帮你把三种状态分好了：
///   等待中（转圈） / 出错（提示 + 重试） / 成功（渲染数据）
///
/// 这一课的数据是本地模拟的，没有连真实网络，所以断网也能跑。
class Lesson07Async extends StatefulWidget {
  const Lesson07Async({super.key});

  @override
  State<Lesson07Async> createState() => _Lesson07AsyncState();
}

class _Lesson07AsyncState extends State<Lesson07Async> {
  late Future<List<_Post>> _future;

  /// 打开这个开关，下次加载就会失败，用来观察"错误态"长什么样
  bool _shouldFail = false;

  /// 计时器演示用的 Stream（第 2 个例子）
  final StreamController<int> _ticker = StreamController<int>();
  Timer? _timer;
  int _tick = 0;
  bool _timerRunning = false;

  @override
  void initState() {
    super.initState();
    // initState 里发起第一次加载。注意这里不需要 setState，
    // 因为此时 build() 还没执行，直接把 Future 存起来就行。
    _future = _FakeApi.fetchPosts(shouldFail: _shouldFail);
  }

  @override
  void dispose() {
    // 定时器和 StreamController 都要手动关掉
    _timer?.cancel();
    _ticker.close();
    super.dispose();
  }

  void _reload() {
    // 把新的 Future 交给 FutureBuilder，它就会重新走一遍加载流程
    setState(() {
      _future = _FakeApi.fetchPosts(shouldFail: _shouldFail);
    });
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      _timer = null;
      setState(() => _timerRunning = false);
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      _tick++;
      // Stream 已经被关掉时再 add 会报错，所以判断一下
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
      intro: '异步的结果有三种：还在加载、失败了、成功了。'
          'FutureBuilder 的价值就是逼你把三种情况都处理掉 —— 而真实项目里，'
          '忘记处理"失败"正是最常见的线上事故来源。',
      children: <Widget>[
        const SectionTitle('1. FutureBuilder：加载中的转圈'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FutureBuilder<List<_Post>>(
            future: _future,
            builder: (BuildContext context, AsyncSnapshot<List<_Post>> snapshot) {
              // 情况一：还没结束，显示转圈
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              // 情况二：抛异常了
              if (snapshot.hasError) {
                return Column(
                  children: <Widget>[
                    Icon(Icons.cloud_off, size: 42, color: theme.colorScheme.error),
                    const SizedBox(height: 10),
                    Text('加载失败：${snapshot.error}'),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: _reload,
                      child: const Text('重试'),
                    ),
                  ],
                );
              }

              // 情况三：拿到数据了
              final List<_Post> posts = snapshot.data ?? const <_Post>[];
              if (posts.isEmpty) {
                return const Text('接口返回了空列表');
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
          title: const Text('模拟网络失败'),
          subtitle: const Text('打开后点"重新加载"，就能看到错误状态'),
          contentPadding: EdgeInsets.zero,
        ),
        FilledButton.icon(
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
          label: const Text('重新加载'),
        ),

        const SectionTitle('2. StreamBuilder：持续到来的数据'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: <Widget>[
              // Stream 和 Future 的区别：Future 只有一次结果，Stream 可以有很多次
              StreamBuilder<int>(
                stream: _ticker.stream,
                initialData: 0,
                builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
                  return Text(
                    '已运行 ${snapshot.data} 秒',
                    style: theme.textTheme.titleMedium,
                  );
                },
              ),
              const Spacer(),
              FilledButton.tonal(
                onPressed: _toggleTimer,
                child: Text(_timerRunning ? '暂停' : '开始'),
              ),
            ],
          ),
        ),

        const SectionTitle('3. 不用 FutureBuilder 的写法'),
        const NoteBox(
          '如果你更喜欢自己控制流程，完全可以写成这样：\n\n'
          '  bool loading = true;\n'
          '  String? error;\n'
          '  List<Post> data = [];\n\n'
          '  Future<void> load() async {\n'
          '    setState(() { loading = true; error = null; });\n'
          '    try {\n'
          '      final result = await api.fetchPosts();\n'
          '      setState(() => data = result);\n'
          '    } catch (e) {\n'
          '      setState(() => error = e.toString());\n'
          '    } finally {\n'
          '      setState(() => loading = false);\n'
          '    }\n'
          '  }\n\n'
          '两种写法没有优劣，FutureBuilder 代码更短，手动写法在需要"下拉刷新 + 分页"时更灵活。',
          icon: Icons.code,
        ),
        const NoteBox(
          '要发真实请求，加一个 http 包（pubspec.yaml 的 dependencies 里写 http: ^1.2.0），'
          '然后 http.get(Uri.parse(url)) 就得到一个 Future<Response>，'
          '用法和这里的 _FakeApi.fetchPosts 一模一样。',
        ),
        const NoteBox(
          '动手练习：把 _FakeApi 的延迟改成 4 秒，观察转圈动画；'
          '再在返回前加一句 print，看看 print 是在 setState 之前还是之后执行的。',
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

/// 一篇帖子（数据模型）
class _Post {
  const _Post({required this.id, required this.title, required this.author});

  final int id;
  final String title;
  final String author;
}

/// 假装这是一个后端接口。
///
/// 真实项目里这个类会被换成 http / dio 的调用，但对界面的用法完全一样 ——
/// 这正是"把网络请求单独封装一层"的意义。
class _FakeApi {
  static Future<List<_Post>> fetchPosts({required bool shouldFail}) async {
    // 用延迟模拟网络耗时
    await Future<void>.delayed(const Duration(milliseconds: 1500));

    if (shouldFail) {
      // throw 出去的异常会被 FutureBuilder 捕获，变成 snapshot.hasError
      throw Exception('连接超时，请检查网络');
    }

    return const <_Post>[
      _Post(id: 1, title: 'Flutter 布局从入门到不报错', author: '海涛'),
      _Post(id: 2, title: 'setState 到底做了什么', author: '海涛'),
      _Post(id: 3, title: 'ListView 嵌套的正确姿势', author: '海涛'),
    ];
  }
}
