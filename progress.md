# 进度报告七 · 可滚动组件与多页面结构

**年级专业**：计算机科学与技术 2025 级　**学号**：20251060066　**姓名**：姚文婷　**提交周**：第 9 周
**作业**：课堂作业七 · 案例复现 app_skeleton（首页网格 → 分类列表 → 详情）
**代码仓库**：https://github.com/18692496298/lecture7

---

## 一、任务理解

本次作业要做的是一个**能真正跳得通的小应用**，不是三张孤立的页面：首页用宫格列出分类，点分类进到该类别的书籍列表，点某一本书进详情页；同时列表页还要能把"选择结果"带回到首页。围绕这个闭环，作业要求五件事：

| 序号 | 要求 | 我理解的验收标准 |
|---|---|---|
| 1 | 案例复现 app_skeleton | 三页能互相跳转，返回不崩；详情页显示的书名与列表点的那一本一致 |
| 2 | 列表分页模拟 | `ListView.builder` + 上拉到底再追加 20 条，数据用完后显示"到底啦"而不是无限转圈 |
| 3 | 命名路由表 | `MaterialApp.routes` 里注册不少于 4 条，跳转统一用 `pushNamed` |
| 4 | 参数与返回值 | 去程用强类型 `Book` 对象塞 `arguments`；回程 `pop` 带值且发起方 `await` 收到 |
| 5 | 组件抽取 | 至少 2 个参数化组件放进 `lib/widgets/`，页面代码变薄 |

另外要求每步一次 Git 提交、报告按模板十节写、AI 使用必须标注。

## 二、环境与工具

- 系统：Windows 11；Flutter 3.35.5（stable）、Dart 3.9.2（`flutter --version` 实测）
- 编辑器 / AI 工具：TraeCode（Trae CN，内置 AI 助手）
- 运行目标：Web（`flutter build web` + Edge 无头截图验证），开发时用 `flutter run -d chrome`
- 依赖镜像：`storage.flutter-io.cn`（国内网络下 pub 与 engine 资源走镜像）
- 验证手段：`flutter analyze`（0 issue）、`flutter test`（5 个 widget 测试全绿）、真实浏览器渲染截图

## 三、过程记录

1. `flutter create` 建工程，得到默认计数器模板；先写 `models/book.dart` 与 `data/books.dart`（8 个分类 × 25 本 = 200 条模拟数据，够分页翻好几页）。
2. 写 `widgets/category_tile.dart`、`widgets/book_tile.dart` 两个参数化组件，先把"重复 UI 抽出来"这件事做完，页面里就不会出现大段重复的 Container。
3. 写 `pages/home_page.dart`：`GridView.count(crossAxisCount: 3)` 铺分类；点击走 `Navigator.pushNamed(context, '/list', arguments: category)`，并用 `await` 接返回值，显示在顶部横幅。
4. 写 `pages/list_page.dart`：`ListView.builder` + `ScrollController` 监听，滚到离底 100px 触发 `_loadMore()`，每次 `skip/take` 追加 20 条；末尾放"哨兵项"（转圈 / 上拉加载更多 / 到底啦）。
5. 写 `pages/detail_page.dart`：`ModalRoute.of(context)!.settings.arguments as Book` 接参，展示价格、借阅次数、编号。
6. 在 `main.dart` 里集中注册路由表（`/`、`/home`、`/list`、`/detail`、`/about`），加 `onGenerateRoute` 兜底提示未注册路由；另做一个独立的"关于页"挂 `/about`，把数据量和路由表清单列出来，答辩时对着讲。
7. 补 `test/widget_test.dart` 五个测试：宫格渲染、三页闭环、分页到底、关于页跳转、回传值生效。
8. 打包 Web 做真机（浏览器）验证并截图；期间踩到中文路径导致 shader 编译失败、Web 端中文缺字等环境问题，逐一处理（见第六节）。
9. 分批提交：脚手架 → 组件 → 三页 → 分页/回传 → 测试与证据，共 5 次提交。

## 四、关键代码

### (1) 命名路由表 + 兜底路由（AI 生成，本人核对语义）

```dart
routes: {
  '/': (context) => const HomePage(),
  '/home': (context) => const HomePage(),        // 主入口别名
  '/list': (context) => const ListPage(),        // 分类列表页
  '/detail': (context) => const DetailPage(),    // 详情页
  '/about': (context) => const AboutPage(),      // 关于页
},
onGenerateRoute: (settings) => MaterialPageRoute(builder: (ctx) {
  return Scaffold(body: Center(child: Text('未注册路由：${settings.name}')));
}),
```

第 1~6 行：五个路径全部命名式注册，页面之间不再写 `MaterialPageRoute`。
第 7~9 行：`onGenerateRoute` 只在路由没注册时触发，拼错路径会落在提示页而不是直接白屏崩掉。

### (2) 去程带货 + 回程带货（本人改写，AI 给了初稿）

```dart
// 首页：去程传分类名，回程 await 接结果
Future<void> _onCategoryTap(String category) async {
  final result = await Navigator.pushNamed(context, '/list', arguments: category) as String?;
  if (result != null && mounted) setState(() => _lastFilter = result);
}

// 列表页：长按选完以后把结果 pop 回上一页
final result = await showModalBottomSheet<String>(...);
if (result != null && mounted) Navigator.pop(context, result);

// 详情页：把 arguments 当强类型 Book 用
final book = ModalRoute.of(context)!.settings.arguments as Book? ?? kBooks.first;
```

第 2~5 行：`await` 是关键——不 await 就"货发了没人收"，`result` 永远是 null。
第 8~9 行：弹层自身也有一个 `pop`，要区分"关弹层"和"关页面"两个 Navigator 层次。
第 12 行：`as Book` 而不是 `as Map`，字段名写错在编译期就报错；后面的 `?? kBooks.first` 是防止把 `/detail` 当初始路由直接打开时空指针。

### (3) 哨兵标记分页（AI 初稿 + 本人修 bug）

```dart
void _loadMore() {
  if (!_hasMore || _loading) return;
  setState(() => _loading = true);
  Future.delayed(const Duration(milliseconds: 200), () {
    if (!mounted) return;
    final next = _filtered.skip(_visible.length).take(kPageSize).toList();
    setState(() {
      _visible.addAll(next);
      _loading = false;
      if (_visible.length >= _filtered.length) _hasMore = false;
    });
  });
}

void _onScroll() {
  if (_controller.position.pixels >= _controller.position.maxScrollExtent - 100 && _hasMore) {
    _loadMore();
  }
}
```

第 2 行：`_loading` 双保险，滚动事件密集触发时不会重复发起"请求"（这里是 200ms 的模拟延迟）。
第 6~10 行：`skip(_visible.length)` 是关键——每次从"已显示条数"处继续取，才不会重复追加同一批。
第 12~13 行：`_visible.length >= _filtered.length` 之后 `_hasMore=false`，配合 `itemBuilder` 里恒定为 `_visible.length + 1` 的哨兵项，才能显示"到底啦"。

### (4) 组件抽取的参数化三问

```dart
class BookTile extends StatelessWidget {
  final Book book;                     // 数据变 → 进参
  final void Function(Book) onTap;     // 行为变 → 回调
  final bool dense;                    // 样式变 → 默认值
  const BookTile({super.key, required this.book, required this.onTap, this.dense = false});
```

## 五、检查点结果

| 检查点 | 结果 | 证据 |
|---|---|---|
| 三页跳转闭环 | 通过：首页 → 列表 → 详情 → 返回列表 → 返回首页，无异常 | `shots/01`、`shots/02`、`shots/03`；测试「首页 → 列表 → 详情 三页闭环」 |
| 详情参数正确 | 通过：点第 1 本进详情，书名 / 作者 / 价格 / 借阅次数 / 编号与列表一致 | `shots/03-详情页参数.png` |
| 列表分页 | 通过：首屏 20 条，滚到底追加剩余 5 条后显示"到底啦 ✨" | 测试「分页模拟」；`shots/02` |
| 命名路由表 ≥4 条 | 通过：`/`、`/home`、`/list`、`/detail`、`/about` 五条，其中 `/about` 是独立页面不是别名 | `lib/main.dart`、`shots/04-关于页.png` |
| 参数与返回值 | 通过：去程 `Book` 强类型；回程长按弹层选择后首页横幅显示"← 列表页回传：高借阅过滤(小说文学)" | 测试「回程带货」 |
| 静态检查 | 通过：`flutter analyze` → `No issues found!` | `shots/05-静态检查与测试.txt` |
| 单元测试 | 通过：`flutter test` → `All tests passed!`（5/5） | `shots/05-静态检查与测试.txt` |

## 六、问题与调试

**问题 1：滚到底不停下来，"到底啦"永远不出现。**
现象：数据一共 25 条，翻到第 25 条后底部仍显示转圈/空白，测试断言 `find.text('到底啦 ✨')` 找不到。
定位：读 `build()` 里 `itemCount: _visible.length + (_hasMore ? 1 : 0)`——数据取完后 `_hasMore` 变 false，哨兵项被整个删掉了，那句"到底啦"根本没机会渲染。
修复：`itemCount` 恒为 `_visible.length + 1`，哨兵内部再按 `_loading / _hasMore` 三种状态显示"转圈 / 上拉加载更多 / 到底啦 ✨"。

**问题 2：回传文案变成 `高借阅过滤(Book(1, 小说文学·《示例书名 1》).category)`。**
现象：长按选完回首页，横幅里显示的是对象而不是分类名。
定位：写成 `'高借阅过滤($book.category)'`，Dart 只把 `$book` 当插值，后面 `.category` 成了字面量。
修复：改成 `'高借阅过滤(${book.category})'`。这个 bug 靠跑测试发现——widget 测试断言了完整文案。

**问题 3：`flutter build web` 报 `Could not write file ... shaders/ink_sparkle.frag`。**
现象：`flutter analyze` 和 `flutter test` 都正常，只有 Web 构建在着色器编译阶段失败。
定位：工程路径 `D:\姚文婷\作业文件夹\lecture7` 含中文，`impellerc` 处理非 ASCII 路径时写文件失败（换成纯英文路径 `D:\l7web` 后同一份代码构建成功，验证了是路径问题而不是代码问题）。
解决：本地验证时把工程复制到纯英文路径构建；源码仓库不受影响，并在 README 里写明这个坑。

**问题 4：Web 端截图里书名出现"方块"缺字。**
现象：列表页书名里的"示例"两个字渲染成缺字方块，但同一串文字在详情页显示正常。
定位：CanvasKit 的中文字体是按需从字体 CDN 拉子集的，本机网络下部分子集没取到就落到缺字形。
解决：用 `fontTools` 把系统 DengXian 按"工程里实际出现的字符"做子集化（246 个汉字 + ASCII，79KB），放进 `assets/fonts/app_cjk.ttf`，`ThemeData` 指定 `fontFamily: 'AppCJK'`；重新构建后全部正常。代价是以后新增文案若出现新汉字要重新生成子集。

**问题 5（预防性修复）：`ScrollController` 监听器注册位置不对。**
原本 `_controller.addListener(_onScroll)` 写在 `didChangeDependencies()` 末尾，而这个钩子会因为主题、MediaQuery 变化被多次调用，监听器会重复叠加。
改为 `initState()` 注册一次，`didChangeDependencies()` 用 `_inited` 标志位保证参数解析与首次加载只做一次。

## 七、AI 使用记录

| # | 用途 | 给 AI 的指令摘要 | AI 输出 | 我的验证方式 |
|---|---|---|---|---|
| 1 | 工程骨架 | "按实践指南七搭 app_skeleton：首页 GridView、列表 ListView.builder、详情接参，路由表集中注册" | 三个页面 + 路由表 + 两个组件初稿 | 逐页跑起来点一遍；`flutter analyze` |
| 2 | 分页逻辑 | "参考书上的哨兵标记，往列表里每次追加 20 条" | `_loadMore()` / `_onScroll()` / 哨兵项 | 写测试断言"到底啦"；发现哨兵被移除后自己改 `itemCount` |
| 3 | 排查回传文案 | "回传结果是 `高借阅过滤(Book(...).category)`，为什么" | 指出插值缺花括号 | 改完重跑测试通过 |
| 4 | Web 构建报错 | 贴 `impellerc` 报错原文 + 工程路径 | 判断为非 ASCII 路径问题 | 复制到 `D:\l7web` 构建成功，确认结论 |
| 5 | 中文字体 | "Web 截图部分汉字是方块，怎么稳定显示" | 建议内置字体子集 | 自己写 `fontTools` 子集脚本，重建后看截图确认 |

AI 的产出全部经过"跑一遍 + 测试断言 + 截图"三步验证才留下；上面第 1、2 项是 AI 初稿被我改过，第 3~5 项是我先定位再请 AI 确认。

## 八、证据截图

| 文件 | 说明 |
|---|---|
| `shots/01-首页分类宫格.png` | 首页 3 列分类宫格，8 个分类（浏览器 1100×800 实拍） |
| `shots/02-分类列表与分页.png` | 点"小说文学"后的列表页，卡片含封面、作者、借阅次数、价格 |
| `shots/03-详情页参数.png` | 详情页展示《示例书名 1》的价格 ¥18.00、借阅 0 次、编号 #0001，证明 arguments 收到的是同一个对象 |
| `shots/04-关于页.png` | 关于页（`/about`）列出 5 条命名路由与数据量，证明路由表集中注册 |
| `shots/05-静态检查与测试.txt` | `flutter analyze` 输出 `No issues found!`；`flutter test` 输出 `All tests passed!`（5/5） |
| `git log --oneline` | 提交记录见仓库首页，5 次提交对应 README / 组件 / 三页 / 分页回传 / 测试证据 |

## 九、自评

| 要求 | 完成情况 | 说明 |
|---|---|---|
| 案例复现 app_skeleton | 完成 | 三页闭环、返回正常、详情参数正确，有截图与测试双重证据 |
| 列表分页模拟 | 完成 | `ListView.builder` + 哨兵标记，每次追加 20 条，到底提示"到底啦" |
| 命名路由表 | 完成 | 5 条，全部命名式，其中 `/about` 是独立页面，另有 `onGenerateRoute` 兜底 |
| 参数与返回值 | 完成 | 去程 `Book` 强类型，回程 `pop` + `await` 在首页横幅生效 |
| 组件抽取 | 完成 | `BookTile`、`CategoryTile` 两个参数化组件 |
| AI 使用标注 | 完成 | 第七节逐条列出用途、指令、输出与验证方式 |
| 代码质量 | 完成 | `flutter analyze` 0 issue，5 个 widget 测试全绿 |
| 不足 | — | 数据是内存里的假数据，刷新即重置；分页用 200ms 延迟模拟，没有真实网络请求（第 11 课接接口再补） |

## 十、一句话收获与下一步计划

**一句话收获**：路由"去程带货、回程带货"的闭环只有把 `arguments` 和 `await pop` 两端都写对才成立，少一端就是"货发了没人收"。

**遗留问题**：列表数据还在内存里、没有真实请求与错误态；`RefreshIndicator` 只认识没接上。

**下次课预习**：网络请求与 JSON 解析（`http` + `dart:convert` + `FutureBuilder`），把这次的假数据换成真实接口，顺手补加载失败重试。
