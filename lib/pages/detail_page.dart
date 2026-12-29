import 'package:flutter/material.dart';
import '../data/books.dart';
import '../models/book.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 接收 ListPage 传来的强类型 Book（去程带货）
    // 若直接把 /detail 当初始路由打开（没有参数），用第一条数据兜底，避免空指针
    final book = ModalRoute.of(context)!.settings.arguments as Book? ?? kBooks.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('详情页'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Color(
                    int.parse(book.coverColor.substring(1), radix: 16) +
                        0xFF000000),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.menu_book, size: 64, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(book.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('${book.author} · ${book.category}',
                style: const TextStyle(color: Colors.black54, fontSize: 14)),
            const SizedBox(height: 16),
            _row('价格', '¥${book.price.toStringAsFixed(2)}'),
            _row('借阅次数', '${book.borrowCount} 次'),
            _row('编号', '#${book.id.toString().padLeft(4, '0')}'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('返回列表'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(width: 90, child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
