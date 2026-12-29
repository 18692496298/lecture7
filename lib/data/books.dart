import '../models/book.dart';

// 8 个分类 × 25 本书 = 200 条模拟数据
// 每个分类 25 条，配合列表页每页 20 条的分页，能真实演示"上拉追加 20 条"
const kCategories = [
  '小说文学', '计算机', '经济管理', '艺术设计',
  '历史传记', '科技科普', '教育学习', '生活百科',
];

const kCoverColors = [
  '#E57373', '#64B5F6', '#81C784', '#FFD54F',
  '#BA68C8', '#4DD0E1', '#FF8A65', '#A1887F',
];

const int kBooksPerCategory = 25;

final List<Book> kBooks = List.generate(kCategories.length * kBooksPerCategory, (i) {
  final cat = kCategories[i ~/ kBooksPerCategory];
  return Book(
    id: i + 1,
    title: '$cat·《示例书名 ${i + 1}》',
    author: '作者${(i % 9) + 1}',
    category: cat,
    price: 18 + (i % 15) * 3.5,
    borrowCount: (i * 7) % 250,
    coverColor: kCoverColors[i % kCoverColors.length],
  );
});
