import 'package:flutter/material.dart';
import '../data/books.dart';

// 第 4 条命名路由：关于页。顺手把本工程的数据量与路由表打印出来，方便答辩时讲
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _routes = {
    '/': '首页（分类宫格）',
    '/home': '首页别名，方便 pushNamed 时语义明确',
    '/list': '分类列表页（分页 + 回传值）',
    '/detail': '书籍详情页（接收 Book 参数）',
    '/about': '本页：工程说明',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于本工程')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('app_skeleton · 课堂作业七',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('数据：${kCategories.length} 个分类 / ${kBooks.length} 本书，列表每页 20 条',
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          const Text('命名路由表', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final e in _routes.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 90,
                    child: Text(e.key,
                        style: const TextStyle(
                            fontFamily: 'monospace', color: Colors.teal)),
                  ),
                  Expanded(child: Text(e.value)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const Text('作业要点对应',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('· GridView / ListView.builder / ScrollController 分页\n'
              '· pushNamed 去程带参，pop 回程带值\n'
              '· BookTile、CategoryTile 两个参数化复用组件'),
        ],
      ),
    );
  }
}
