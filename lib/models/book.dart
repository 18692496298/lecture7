// Book 模型：课程要求的"强类型模型"，用于路由 arguments
// 去程传参直接把 Book 实例塞进 arguments，目标页 as Book 接收
class Book {
  final int id;
  final String title;
  final String author;
  final String category;       // 分类名（首页网格按此过滤）
  final double price;
  final int borrowCount;      // 借阅次数
  final String coverColor;     // 封面背景色（演示用，避免依赖资源文件）

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.price,
    required this.borrowCount,
    required this.coverColor,
  });

  @override
  String toString() => 'Book($id, $title)';
}
