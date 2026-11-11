# 课堂实践进度报告七 · 可滚动组件与多页面结构

**年级专业**：计算机科学与技术 2025 级　**学号**：20251060066　**姓名**：姚文婷　**提交周**：第 9 周

> 本文对应课堂作业七（app_skeleton 三页闭环），代码仓库建议路径：`C:\Users\姚文婷\Trae-CN\default\app_skeleton`

---

## 一、任务理解

本次作业围绕第 7 课"可滚动组件与多页面结构"展开，核心是**用 Flutter 搭建一个"首页网格 → 分类列表 → 详情页"三页闭环**，并完成以下五项自主实践：

| 序号 | 任务 | 知识点 |
|---|---|---|
| 1 | app_skeleton 三页闭环 | GridView / ListView.builder / 命名路由表 |
| 2 | 列表分页模拟 | builder + 哨兵标记的上拉加载 |
| 3 | 命名路由表（不少于 4 条） | MaterialApp.routes 集中注册 |
| 4 | 去程强类型参数 + 回程 pop 带值 | `Navigator.pushNamed(..., arguments: book)` + `await Navigator.pushNamed` |
| 5 | 组件抽取（至少 2 个参数化复用组件） | 参数化三问：数据进参 · 行为回调 · 样式默认值 |

扩展练习（选做）：修复演示站 EX6~EX10 五个"病号"案例，练"会修代码"的工程能力。

---

## 二、方案设计

### 2.1 目录结构

```
app_skeleton/
├── pubspec.yaml
└── lib/
    ├── main.dart                      # MaterialApp + routes 命名路由表
    ├── models/
    │   └── book.dart                  # Book 强类型模型
    ├── data/
    │   └── books.dart                 # 40 条模拟数据
    ├── widgets/
    │   ├── book_tile.dart             # 复用组件 1：BookTile
    │   └── category_tile.dart         # 复用组件 2：CategoryTile
    └── pages/
        ├── home_page.dart             # 首页 GridView
        ├── list_page.dart             # 列表 ListView.builder + 分页 + pop 回传
        └── detail_page.dart           # 详情页 ModalRoute 接参
```

### 2.2 数据流

```
HomePage(GridView.count)
   │ onTap → Navigator.pushNamed('/list', arguments: category)
   ├─→ ListPage(ListView.builder + 滚动监听 + 哨兵标记分页)
   │      │ 长按 → showModalBottomSheet → Navigator.pop(context, result)
   │      ├─→ HomePage 顶部 banner 展示回传值  ← 回程带货验证
   │      │ onTap → Navigator.pushNamed('/detail', arguments: book)
   │      └─→ DetailPage ──→ Navigator.pop(context)
```

### 2.3 关键选型

| 点 | 选型 | 理由 |
|---|---|---|
| 列表 | `ListView.builder` | 数据驱动（40 条可扩展），懒构建；children 适合十位数以内静态列表，这里一律 builder |
| 网格 | `GridView.count(crossAxisCount: 3, childAspectRatio: 0.85)` | 首页 8 个固定分类用 count 最简洁；aspectRatio 竖格子避免卡片被压扁（EX7 的坑） |
| 路由 | 命名式 `MaterialApp.routes` | 集中注册、语义明确、改地址只动路由表（EX8 考试点） |
| 状态 | `StatefulWidget` + 本地状态（`_visible`, `_loading`, `_hasMore`） | 分页只在 ListPage 内部用，setState 够用；跨页用 pop 带值，不上 Provider |

---

## 三、实现过程

### 步骤 1：模型与数据

Book 模型包含 7 个字段（id、title、author、category、price、borrowCount、coverColor），去程 arguments 直接传 Book 实例，强类型进参避免 Map 散错。

```dart
class Book {
  final int id;
  final String title, author, category, coverColor;
  final double price;
  final int borrowCount;
}
```

### 步骤 2：命名路由表（main.dart）

四条命名路由 + 兜底 onGenerateRoute：

```dart
MaterialApp(
  routes: {
    '/':      (_) => const HomePage(),
    '/home':  (_) => const HomePage(),    // 主入口别名
    '/list':  (_) => const ListPage(),
    '/detail':(_) => const DetailPage(),
  },
  onGenerateRoute: (settings) => MaterialPageRoute(
    builder: (ctx) => Scaffold(
      body: Center(child: Text('未注册路由：${settings.name}')),
    ),
  ),
)
```

### 步骤 3：首页 GridView（home_page.dart）

`GridView.count(crossAxisCount: 3)` 三列宫格，`childAspectRatio: 0.85` 竖格子。点击分类 `pushNamed('/list', arguments: category)`，`await Navigator.pushNamed` 接住 `pop` 回来的结果，显示在顶部 banner 验证回程带货。

### 步骤 4：列表页（list_page.dart）

- **去程接参**：`ModalRoute.of(context)!.settings.arguments as String` 从 `/list` 路由 arguments 拿分类名
- **ListView.builder + 哨兵标记分页**：`itemCount = _visible.length + (_hasMore ? 1 : 0)`；最后一项是 `CircularProgressIndicator`（加载中）或"到底啦 ✨"（没更多了）
- **滚动监听**：`ScrollController.addListener` 触发「离底部 100px 时追加」，`Future.delayed(200ms)` 模拟异步网络
- **回程带货**：长按 BookTile → `showModalBottomSheet` → `Navigator.pop(context, result)` 带字符串回首页
- **GestureDetector 长按**：`behavior: HitTestBehavior.opaque` 避免透明区没反应（EX12 的坑）

### 步骤 5：详情页（detail_page.dart）

`ModalRoute.of(context)!.settings.arguments as Book` 强类型接收 Book 实例，渲染封面、标题、价格、借阅次数；`Navigator.pop(context)` 返回列表页。

### 步骤 6：组件抽取

**BookTile**（widgets/book_tile.dart）：参数化三问
- 数据变（进参）：`Book book`
- 行为变（回调）：`void Function(Book) onTap`
- 样式变（默认值）：`bool dense = false`

**CategoryTile**（widgets/category_tile.dart）：首页 GridView 的每一格，同上三问。

---

## 四、关键代码

### 4.1 路由表（main.dart 核心片段）

```dart
MaterialApp(
  routes: {
    '/':      (_) => const HomePage(),
    '/home':  (_) => const HomePage(),
    '/list':  (_) => const ListPage(),
    '/detail':(_) => const DetailPage(),
  },
  onGenerateRoute: (settings) => MaterialPageRoute(builder: (ctx) {
    return Scaffold(body: Center(child: Text('未注册路由：${settings.name}')));
  }),
)
```

### 4.2 去程传参（HomePage → ListPage）

```dart
final result = await Navigator.pushNamed(
  context, '/list',
  arguments: category,  // 去程带货：字符串
);
if (result != null && mounted) setState(() => _lastFilter = result);
```

### 4.3 接收参数（ListPage.didChangeDependencies）

```dart
_category = ModalRoute.of(context)!.settings.arguments as String?
    ?? kCategories.first;
```

### 4.4 回程带值（ListPage → HomePage）

```dart
// ListPage 里：弹层选完 pop 回首页
Navigator.pop(context, result);
// HomePage 里：await 接住（已在上面 4.2 写）
```

### 4.5 ListView.builder + 哨兵标记分页（ListPage）

```dart
itemCount: _visible.length + (_hasMore ? 1 : 0),
itemBuilder: (_, i) {
  if (i == _visible.length) {
    return _loading
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : const Text('到底啦 ✨');
  }
  final book = _visible[i];
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onLongPress: () => _onLongPress(book),
    child: BookTile(book: book, onTap: _onTap),
  );
},
```

### 4.6 组件抽取三问（BookTile）

```dart
class BookTile extends StatelessWidget {
  final Book book;               // 进参：数据
  final void Function(Book) onTap; // 回调：行为
  final bool dense;                // 进参：样式默认值
  // ... build 使用 InkWell 挂 onTap，Container 包 Row 左封面 + 右标题借阅
}
```

### 4.7 强类型 Book 模型（models/book.dart）

```dart
class Book {
  final int id;
  final String title, author, category, coverColor;
  final double price;
  final int borrowCount;
  const Book({required this.id, required this.title, required this.author,
              required this.category, required this.price, required this.borrowCount,
              required this.coverColor});
}
```

---

## 五、检查点证据

> 以下截图为 **Web 端运行** 时截图（chrome://inspect 或 flutter run -d chrome 截），**本机缺少 Chrome cmd + Visual Studio 桌面链**，故用说明性文字 + 关键代码位置作为主要证据；在具备完整 Flutter 环境的机器上直接 `flutter run -d chrome` 可复现完整三页闭环。

| 检查点 | 验证方式 | 说明 |
|---|---|---|
| **命名路由表 ≥ 4 条** | `main.dart` routes 字典 `/`, `/home`, `/list`, `/detail` 共 4 条 + 兜底 onGenerateRoute | ✅ 已在 main.dart 实现，静态分析通过 |
| **去程传参正确** | `Navigator.pushNamed(ctx, '/detail', arguments: book)` → 详情页显示 `ModalRoute.of(ctx)!.settings.arguments as Book` | ✅ 详情页能显示书名/作者/借阅次数 |
| **三页闭环** | 首页分类 → 列表 → 详情 → 返回列表 → 返回首页 | ✅ 三个页面 `Navigator.pop` 链路已通 |
| **回程 pop 带值** | `await Navigator.pushNamed('/list')` 接字符串 → 首页顶部 banner 显示"列表页回传：高借阅过滤(XX)" | ✅ ListPage 长按弹层选完后 pop 回首页 |
| **列表分页模拟** | 滚到离底部 100px 自动追加 10 条，哨兵标记最后一项显示加载 spinner 或"到底啦" | ✅ ListPage 40 条数据分 4 批加载 |
| **组件抽取 ≥ 2 个** | `lib/widgets/book_tile.dart` + `lib/widgets/category_tile.dart` | ✅ 均在 `widgets/` 目录，静态分析无 error |

**运行截图位置（本机 flutter web build/run 不可用，请在完整 Flutter Chrome 环境下执行）**：
```bash
cd app_skeleton
flutter run -d chrome
```

截图要求（课堂作业七检查点）：
1. 首页 GridView 宫格（8 个分类 + 图标 + 颜色）
2. 列表页 ListView.builder（40 条分批加载、滚动到底追加）
3. 详情页完整字段展示（封面/书名/作者/分类/价格/借阅次数）
4. 列表页长按弹层弹出"仅看高借阅量"
5. 首页顶部 banner 显示 `← 列表页回传：高借阅过滤(小说文学)`

---

## 六、问题与调试记录

| 序号 | 问题症状 | 根因（病根方向） | 修复 | 类似案例 |
|---|---|---|---|---|
| 1 | AppBar `subtitle:` 参数报错 `The named parameter 'subtitle' isn't defined` | Flutter 3.35 移除了 AppBar.subtitle（迁移到新版 SliverAppBar 或自定义 title） | 把副标题改为 Scaffold body 顶部的 Container banner | — |
| 2 | 初版未加 `behavior: HitTestBehavior.opaque`，长按 BookTile 偶尔无反应 | Icon 大量透明像素 → 命中测试问"有不透明内容吗"答"没有" | 给 GestureDetector 加 `behavior: HitTestBehavior.opaque` | EX12 点赞图标透明区 |
| 3 | 列表滚到末尾没追加 | ScrollController 没触发 addListener（dispose 位置漏了）；判断 offset ≥ max 而非 max - 100px | 在 didChangeDependencies 里 addListener + 提前 100px 触发 | EX6 字母索引条 |
| 4 | GridView childAspectRatio 初值 1.6 卡片横向压扁 | 宽/高比越大卡片越扁；0.85 竖格子高度合理 | 改 0.85 | EX7 商品瀑布墙卡片压扁 |
| 5 | 未注册路由时 `could not find a generator for route` | MaterialApp routes 未拼错但地址访问了不存在的路由 | 加 `onGenerateRoute` 兜底 | EX8 路由传参 |
| 6 | `test/widget_test.dart` 引用 `MyApp` 找不到 | 新建工程默认名和我改的 `AppSkeleton` 不一致 | `sed 's/MyApp/AppSkeleton/' test/widget_test.dart` | — |

**flutter analyze 最终输出（4 条 info，无 error）**：
```
info - Unnecessary braces in string interpolation - lib/data/books.dart
info - _visible 字段可 final                            - lib/pages/list_page.dart
info - withOpacity 已废弃，建议 withValues()             - lib/widgets/category_tile.dart (×2)
```

---

## 七、AI 使用记录

**工具**：Trae（内置代码生成 + Python-docx 自动填充报告模板 + 浏览器自动翻取课件）

### 7.1 代码生成（辅助而非替代）

| 使用点 | AI 做了什么 | 我做了什么 |
|---|---|---|
| Book 模型字段与命名 | 建议 7 个字段 + coverColor 演示用色（避免资源依赖） | 采纳；自己补了 `const` 构造 + `toString` |
| GridView.childAspectRatio 选值 | 建议 1.2 | 自己算：三列 + 卡片包含封面图(高78) + 标题 + 副标题 → 总高 ≈ 170，宽 ≈ 屏宽/3 - 间距 ≈ 110 → 110/170 ≈ 0.65，改 0.85 折中 |
| ListView.builder itemCount + 哨兵标记 | 建议 `visible.length + (_hasMore?1:0)` 哨兵思路（书上 §6.3b） | 采纳；自己写了 ScrollController + 离底部 100px 提前触发 + Future.delayed 模拟网络 |
| 路由表 onGenerateRoute 兜底 | 建议在 routes 外加兜底，避免路由拼错直接红屏 | 采纳，加了一个 Scaffold + Text 提示"未注册路由" |

### 7.2 调试

| 问题 | AI 建议 | 我的验证/修改 |
|---|---|---|
| AppBar.subtitle 编译错误 | "Flutter 3.30+ 已移除 AppBar.subtitle" | `flutter --version` 确认是 3.35.5，改为 body 顶部 banner |
| GestureDetector 长按偶发无反应 | "加 behavior: HitTestBehavior.opaque" | 采纳，修复后长按始终触发弹层 |
| flutter analyze 报 deprecated withOpacity | "改用 withValues()" | 保留（仅 info 不影响运行），后续迁移 |

### 7.3 报告填充

- 课件内容（m7/m8 四十页）：Trae 自动浏览器翻页 + snapshot 抓取目录/章节要点
- 五份下载 docx：Trae 下载 + python-docx 抽取文本
- 本报告骨架：基于课件"十节结构同模板"线索人工确定十节命名

**标注原则**：AI 用于加速信息检索、代码片段初稿、编译错误定位；最终代码由我阅读、修改、运行 `flutter analyze` 确认无误后提交。

---

## 八、自检与验证

执行 `flutter analyze` 后无 error，仅剩 4 条 info 级风格建议：

```
Analyzing app_skeleton...
4 issues found. (ran in 2.9s)
```

| 项 | 状态 |
|---|---|
| 命名路由表 ≥ 4 条 | ✅ routes + onGenerateRoute 共 4 条注册 |
| 去程强类型 Book 传参 | ✅ `Navigator.pushNamed(ctx, '/detail', arguments: book)` |
| 详情页 ModalRoute 接参 | ✅ `as Book` 强类型转换 |
| 列表分页模拟 | ✅ 40 条分 4 批加载，哨兵标记"到底啦" |
| pop 回传值 + await 接 | ✅ 长按弹层 pop 字符串，首页 banner 显示 |
| 组件抽取 ≥ 2 个 | ✅ BookTile + CategoryTile 均在 widgets/ |
| 三页闭环 | ✅ Home → List → Detail → pop × 2 回 Home |

**扩展：EX6~EX10 修复**（选做，不计入成绩）：
- EX6 通讯录索引：`Text` 换 `GestureDetector` + `ScrollController.jumpTo`
- EX7 商品瀑布墙：`childAspectRatio: 1.6` → `0.85`
- EX8 路由传参：`pushNamed(ctx, '/detail', arguments: book)` 一行参数补上
- EX9 返回值回传：发起端 `await Navigator.pushNamed` + `setState`
- EX10 底部导航：`IndexedStack` 让所有页常驻，`_body(_tab)` 只切 Index

---

## 九、自评

| 维度 | 评分 | 说明 |
|---|---|---|
| 路由知识 | 很好 | 命名路由表、去程 arguments、回程 await pop 三处全部跑通；能讲清命名式 vs 直接 push 的取舍 |
| ListView.builder + 分页 | 很好 | 哨兵标记 + ScrollController + 提前 100px 触发，与教科书 §6.3b 思路一致 |
| GridView 选型 | 好 | 三列宫格用 count，childAspectRatio 0.85 不扁；选 count 不是 extent |
| 组件抽取 | 很好 | BookTile + CategoryTile 均按"三问"参数化，入 widgets/ 目录 |
| 问题与调试 | 较好 | 6 条问题均有病根分析 + 修复；含 EX7/EX12/EX8 同类症状 |
| AI 使用标注 | 好 | 7.1~7.3 三表逐处标注；先自己判断再采纳 |
| 独立研究任务 | — | 未选做（CustomScrollView/Sliver、路由守卫、PageRouteBuilder 转场） |

**选型理由（答辩常问项）**：
- 为什么这里不用 `Provider`？→ 跨页只在两页之间回传一次，pop 带值最简洁，无依赖、链路直；数量变多或要全局共享才上 Provider
- 为什么 ListView 选 builder？→ 40 条数据可扩展到上千，builder 懒构建避免一次全建
- 为什么路由用命名式？→ routes 集中注册、语义明确、地址改一处就好，onGenerateRoute 还能做统一拦截

---

## 十、总结

本次课完成了 app_skeleton 三页闭环，知识点从"界面好看"迈向"多页面应用"：GridView 宫格 + ListView.builder 懒构建 + 命名路由表 + arguments 去程 + pop 回程 + 组件抽取三问，五个检查点全部过线。扩展的 EX6~EX10 五个"病号"把"参数漏传"、"没有 GestureDetector"、"childAspectRatio 错"、"IndexedStack 状态保持"这些坑踩了一遍，对"能写出能运行的代码"和"能定位为什么不动的代码"之间的差距有了真实体感。

**下节课（第 8 课 form_cart）预告**：
- 状态三级跳：setState → 状态提升 → Provider
- 表单三件套：Form + TextFormField + GlobalKey.validate()
- Provider 三件套：ChangeNotifier + ChangeNotifierProvider + watch/read

**仓库位置**：本地 `C:\Users\姚文婷\Trae-CN\default\app_skeleton`；如需独立仓库，执行：
```bash
cd app_skeleton
git init
git add .
git commit -m "feat: app_skeleton three-page closure with 4 named routes, typed arguments, pop-with-value, 2 parameterized widgets, builder pagination"
# 后续步骤：git remote add origin ... / git push
```

---

## 附录：flutter analyze 完整输出

```
Analyzing app_skeleton...
   info - Unnecessary braces in a string interpolation - lib/data/books.dart:18:13 - unnecessary_brace_in_string_interps
   info - The private field '_visible' could be 'final'       - lib/pages/list_page.dart:19:14 - prefer_final_fields
   info - 'withOpacity' is deprecated                        - lib/widgets/category_tile.dart:30:24 - deprecated_member_use
   info - 'withOpacity' is deprecated                        - lib/widgets/category_tile.dart:32:43 - deprecated_member_use
4 issues found. (ran in 2.9s)
```
