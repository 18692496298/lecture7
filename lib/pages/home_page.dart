import 'package:flutter/material.dart';
import '../data/books.dart';
import '../widgets/category_tile.dart';

class HomePage extends StatefulWidget {
  // 首页 AppBar 副标题：接收 ListPage pop 回传的过滤结果
  final String? filterEcho;
  const HomePage({super.key, this.filterEcho});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _icons = [
    Icons.menu_book, Icons.computer, Icons.business, Icons.palette,
    Icons.history_edu, Icons.science, Icons.school, Icons.restaurant,
  ];
  final _colors = [
    Colors.red, Colors.blue, Colors.green, Colors.purple,
    Colors.orange, Colors.teal, Colors.indigo, Colors.amber,
  ];
  String? _lastFilter;

  @override
  void initState() {
    super.initState();
    _lastFilter = widget.filterEcho;
  }

  // 点击分类 → pushNamed 去 ListPage，带分类参数；await 接住 pop 回传值
  Future<void> _onCategoryTap(String category) async {
    final result = await Navigator.pushNamed(
      context,
      '/list',
      arguments: category,
    ) as String?;
    if (result != null && mounted) {
      setState(() => _lastFilter = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 app_skeleton · 首页'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: '关于本工程',
            onPressed: () => Navigator.pushNamed(context, '/about'),
          ),
        ],
      ),
      body: Column(
        children: [
          // pop 回传值展示在顶部——验证"回程带货"
          if (_lastFilter != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: Colors.orange.shade50,
              child: Text('← 列表页回传：$_lastFilter',
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 12)),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              // 首页用 GridView.count 三列宫格
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
                children: [
                  for (int i = 0; i < kCategories.length; i++)
                    CategoryTile(
                      category: kCategories[i],
                      iconData: _icons[i],
                      color: _colors[i],
                      onTap: _onCategoryTap,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
