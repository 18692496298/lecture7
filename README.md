# lecture7 · app_skeleton（课堂作业七）

移动应用软件开发实训 · 第 7 课「可滚动组件与多页面结构」课堂作业。
用 Flutter 搭一个「首页分类网格 → 分类列表 → 书籍详情」的三页闭环小应用，重点练可滚动组件与命名路由。

## 功能

| 页面 | 内容 | 用到的知识点 |
|---|---|---|
| 首页 `/` | 3 列分类宫格，点击进列表；顶部横幅显示列表页回传的结果 | `GridView.count`、`Expanded`、`pushNamed` + `await` 接返回值 |
| 列表页 `/list` | 该分类下的书籍列表，上拉自动追加 20 条，加载完显示「到底啦」 | `ListView.builder`、`ScrollController` 监听、哨兵标记分页 |
| 详情页 `/detail` | 展示书名、作者、价格、借阅次数、编号 | `ModalRoute.of(context)!.settings.arguments as Book` 接参 |
| 关于页 `/about` | 工程说明：数据量、路由表清单、作业要点对应 | 第 4 条独立命名路由，从首页 AppBar 信息按钮进入 |

交互补充：列表页**长按**任意一本书 → 底部弹层选「仅看高借阅量」→ `Navigator.pop` 把结果带回首页并显示在顶部横幅（验证回程带货）。

## 目录结构

```
lecture7/
├── lib/
│   ├── main.dart                 # MaterialApp + routes 命名路由表（5 条）
│   ├── models/book.dart          # Book 强类型模型（路由 arguments 用）
│   ├── data/books.dart           # 8 分类 × 25 本 = 200 条模拟数据
│   ├── pages/
│   │   ├── home_page.dart        # 首页 GridView + 接收 pop 返回值
│   │   ├── list_page.dart        # 列表 ListView.builder + 分页 + pop 带回
│   │   ├── detail_page.dart      # 详情页接参展示
│   │   └── about_page.dart       # 关于页（第 4 条独立路由）
│   └── widgets/
│       ├── book_tile.dart        # 复用组件 1（数据进参 + onTap 回调 + dense 样式开关）
│       └── category_tile.dart    # 复用组件 2（分类名 + 图标 + 颜色 + onTap）
├── assets/fonts/app_cjk.ttf      # 中文字体子集（约 77KB，见下方说明）
├── test/widget_test.dart         # 5 个 widget 测试：宫格 / 三页闭环 / 分页 / 关于页 / 回传
├── shots/                        # 运行截图与验证输出（证据）
└── progress.md                   # 进度报告七（与提交到雨课堂的内容一致）
```

## 运行

```bash
flutter pub get
flutter run -d chrome     # 或 -d windows / 真机
flutter analyze           # 期望：No issues found!
flutter test              # 期望：All tests passed!
```

> 注意：工程目录若含中文路径，`flutter build web` 会在着色器编译阶段报
> `Could not write file ... shaders/ink_sparkle.frag`（impellerc 对非 ASCII 路径的已知问题）。
> 把工程复制到纯英文路径（如 `D:\l7web`）再构建即可，`flutter run` / `flutter test` 不受影响。

## 命名路由表

`lib/main.dart` 里集中注册，全部用命名式跳转，没有一处散落的 `Navigator.push(MaterialPageRoute(...))`：

```dart
routes: {
  '/': (context) => const HomePage(),
  '/home': (context) => const HomePage(),      // 主入口别名
  '/list': (context) => const ListPage(),       // 分类列表
  '/detail': (context) => const DetailPage(),   // 详情
  '/about': (context) => const AboutPage(),     // 关于页
}
```

## 关于内置字体

Web 端（CanvasKit）的中文字体是按需从 CDN 下载的子集，网络不稳时会缺字（截图里出现方块）。
为此用 `fontTools` 把系统字体 DengXian 按「本工程实际用到的字符」做了子集化（77KB）放进 `assets/fonts/`，
并在 `ThemeData` 里指定 `fontFamily: 'AppCJK'`。新增文案若用到新汉字，需要重新生成子集，否则可能显示方块。

## AI 使用说明

本次作业按课程要求使用 TraeCode（AI 编程助手）辅助：页面骨架、分页逻辑与路由表由 AI 生成初稿，
本人负责运行验证、定位并修复下面的问题，问题与修复过程记在 `progress.md` 第六节。

1. `ScrollController` 的监听器写在 `didChangeDependencies` 里，依赖变化时会重复注册（改为 `initState` 注册一次，`didChangeDependencies` 用标志位只初始化一次）；
2. `'高借阅过滤($book.category)'` 少了花括号，插值只吃掉 `$book`，回传文案变成 `高借阅过滤(Book(1, 小说文学·《示例书名 1》).category)`；
3. `itemCount` 用 `+ (_hasMore ? 1 : 0)` 导致数据加载完后哨兵项被移除，「到底啦」永远不显示；
4. Web 端中文缺字，补了中国字体子集。

## 作业对应关系

| 要求 | 落点 |
|---|---|
| 案例复现 app_skeleton 三页闭环 | `pages/` 三个页面 + `main.dart` 路由表 |
| 列表分页模拟（builder + 上拉加载） | `list_page.dart` 的 `_loadMore()` / `_onScroll()` |
| 命名路由表（≥4 条） | `main.dart` 的 `routes`（5 条） |
| 参数与返回值 | `pushNamed(arguments: Book)` / `await` + `pop(result)` |
| 组件抽取（≥2 个参数化组件） | `widgets/book_tile.dart`、`widgets/category_tile.dart` |
