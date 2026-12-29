import 'package:flutter/material.dart';
import '../data/books.dart';
import '../models/book.dart';
import '../widgets/book_tile.dart';

/// 列表页：
/// 1) ListView.builder + 哨兵标记的分页模拟——追加 20 条，没有更多了就显示"到底"
/// 2) 长按 BookTile → 底部弹层选过滤，Navigator.pop 回首页
class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late final String _category;
  List<Book> _filtered = [];
  final List<Book> _visible = []; // 已追加的"当前页"数据
  bool _loading = false;
  bool _hasMore = true;
  final ScrollController _controller = ScrollController();
  bool _inited = false; // didChangeDependencies 可能被多次调用，只初始化一次

  static const int kPageSize = 20; // 每次追加 20 条

  @override
  void initState() {
    super.initState();
    // 监听器只在 initState 注册一次，避免 didChangeDependencies 多次触发导致重复监听
    _controller.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    // 接收首页 pushNamed 传来的分类参数（去程强类型参数）
    _category = ModalRoute.of(context)!.settings.arguments as String? ?? kCategories.first;
    _filtered = kBooks.where((b) => b.category == _category).toList();
    _loadMore();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _loadMore() {
    if (!_hasMore || _loading) return;
    setState(() => _loading = true);
    // 模拟异步
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      final next = _filtered
          .skip(_visible.length)
          .take(kPageSize)
          .toList();
      setState(() {
        _visible.addAll(next);
        _loading = false;
        if (_visible.length >= _filtered.length) _hasMore = false;
      });
    });
  }

  void _onScroll() {
    // 滚到离底部还有 100px 时触发追加
    if (_controller.position.pixels >=
            _controller.position.maxScrollExtent - 100 &&
        _hasMore) {
      _loadMore();
    }
  }

  // 长按弹层：选完过滤条件 → pop 回首页（回程带货）
  Future<void> _onLongPress(Book book) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.filter_alt),
              title: const Text('仅看高借阅量'),
              subtitle: const Text('> 100 次'),
              onTap: () => Navigator.pop(ctx, '高借阅过滤(${book.category})')),
          ListTile(
              leading: const Icon(Icons.close),
              title: const Text('取消'),
              onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
    if (result != null && mounted) {
      Navigator.pop(context, result);
    }
  }

  // 点击 → 跳详情，强类型 Book 实例直接塞 arguments
  void _onTap(Book book) {
    Navigator.pushNamed(context, '/detail', arguments: book);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$_category · 列表')),
      body: ListView.builder(
        controller: _controller,
        itemCount: _visible.length + 1,
        itemBuilder: (context, i) {
          // 哨兵标记：最后一项（加载中 / 上拉加载更多 / 到底）
          if (i == _visible.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_hasMore ? '上拉加载更多' : '到底啦 ✨',
                        style: const TextStyle(color: Colors.black45)),
              ),
            );
          }
          final book = _visible[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: () => _onLongPress(book),
            child: BookTile(book: book, onTap: _onTap),
          );
        },
      ),
    );
  }
}
