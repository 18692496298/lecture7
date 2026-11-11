import 'package:flutter/material.dart';
import '../models/book.dart';

/// 组件抽取 1：BookTile
/// 参数化三问：
/// 1) 数据变（进参）—— Book book
/// 2) 行为变（回调）—— void Function(Book) onTap
/// 3) 样式变（默认值）—— dense 默认 false
class BookTile extends StatelessWidget {
  final Book book;
  final void Function(Book) onTap;
  final bool dense;

  const BookTile({
    super.key,
    required this.book,
    required this.onTap,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(book),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            // 封面
            Container(
              width: dense ? 44 : 56,
              height: dense ? 60 : 78,
              decoration: BoxDecoration(
                color: Color(int.parse(book.coverColor.substring(1), radix: 16) + 0xFF000000),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.menu_book, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            // 标题 + 分类 + 借阅
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('${book.author} · ${book.category}',
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Chip(
                        label: Text('${book.borrowCount} 次'),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Colors.orange.shade50,
                      ),
                      const SizedBox(width: 8),
                      Text('¥${book.price.toStringAsFixed(1)}',
                          style: TextStyle(
                              color: Colors.red.shade600,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
