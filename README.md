# Flutter 入门 8 课 · 可运行 Demo

一个边跑边学的 Flutter 入门项目。打开就能跑，每一课都有可交互的示例 + 详细中文注释。

## 快速开始

```bash
cd flutter_learn_demo

# 看有哪些可以跑的设备
flutter devices

# 在 Chrome 里跑（最快，推荐先看效果）
flutter run -d chrome

# 在 Windows 桌面上跑（需要装 Visual Studio 的 C++ 桌面开发组件）
flutter run -d windows
```

跑起来之后，**改代码保存，界面会立刻热重载**，不用重启。
终端里按 `r` 是热重载，按 `R` 是热重启（重置状态），按 `q` 退出。

## 目录结构

```
lib/
├── main.dart                      入口 + 首页课程列表 + 全局主题
├── models/
│   └── lesson.dart                课程数据模型
├── widgets/
│   └── lesson_scaffold.dart       每课共用的页面外壳 + 小节标题 + 提示卡片
└── lessons/
    ├── lesson01_basics.dart       01 认识 Widget
    ├── lesson02_layout.dart       02 布局
    ├── lesson03_lists.dart        03 列表
    ├── lesson04_state.dart        04 状态
    ├── lesson05_forms.dart        05 表单
    ├── lesson06_navigation.dart   06 页面跳转
    ├── lesson07_async.dart        07 异步
    └── lesson08_todo_app.dart     08 综合实战
```

## 八课大纲

| 课 | 主题 | 核心知识点 |
| --- | --- | --- |
| 01 | 认识 Widget | Text / Icon / 按钮 / Container、`style` 的传递方式 |
| 02 | 布局 | Row / Column、`mainAxisAlignment`、`Expanded`、Stack、溢出报错怎么修 |
| 03 | 列表 | `ListView.builder`、下拉刷新、滑动删除、`GridView`、嵌套列表要写 `shrinkWrap` |
| 04 | 状态 | `StatefulWidget`、`setState` 的更新公式、状态提升、`ValueNotifier` |
| 05 | 表单 | `Form` + `GlobalKey`、`TextFormField`、`validator`、开关/多选/单选/滑块 |
| 06 | 页面跳转 | `Navigator.push/pop`、传参、用 `pop` 带回数据、弹窗与底部弹层 |
| 07 | 异步 | `Future`、`async/await`、`FutureBuilder` 三态、`StreamBuilder` |
| 08 | 综合实战 | 待办清单：`ChangeNotifier` + `ListenableBuilder` 组装完整 App |

## 建议的学习方式

1. **先跑起来**，把 8 课都点一遍，有个整体印象。
2. **再打开源码**，对照页面上看到的东西读注释。
3. **改代码**。这是最重要的一步 —— 每课最后都有一个「动手练习」，做完再往下走。
4. 遇到不认识的 Widget，去 [Flutter API 文档](https://api.flutter.dev/) 搜类名，
   每个组件页面顶部都有一句话说明和可直接运行的示例。

## 新手最容易遇到的三个报错

**1. `RenderFlex overflowed by xx pixels`**
Row / Column 里的内容超出了可用空间。解决办法：外面套 `SingleChildScrollView`、
改用 `Wrap` 或 `ListView`、给子项加 `Expanded` / `Flexible`。

**2. `Vertical viewport was given unbounded height`**
把可滚动组件（ListView / GridView）放进了另一个可滚动组件（比如 Column、外层 ListView）。
解决办法：内层加 `shrinkWrap: true` + `physics: NeverScrollableScrollPhysics()`，
或者给外层一个固定高度（`SizedBox(height: ...)`）。

**3. `setState() called after dispose()`**
异步操作结束后页面已经关闭了，还去调 `setState`。
解决办法：`await` 之后先写 `if (!mounted) return;`。

## 下一步学什么

- **状态管理**：先理解 `ChangeNotifier`，再上 `Provider` 或 `Riverpod`（先别碰 Bloc）
- **网络请求**：`http` 或 `dio`，配 `json_serializable` 做模型解析
- **本地存储**：`shared_preferences`（简单键值）、`sqflite` / `drift`（数据库）
- **路由进阶**：`go_router`，适合做深链接和嵌套路由
- **调试**：`flutter devtools`，能看 Widget 树、性能帧率、网络请求

## 参考资料

- [Flutter 官方文档](https://docs.flutter.dev/)
- [API 索引（最好用的查询入口）](https://api.flutter.dev/)
- [Widget 目录（带截图，按功能分类）](https://docs.flutter.dev/ui/widgets)
- [Dart 语言概览](https://dart.dev/language)
