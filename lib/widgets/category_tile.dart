import 'package:flutter/material.dart';

/// 组件抽取 2：CategoryTile
/// 首页 GridView 分类入口卡片。
/// 参数化：
/// 1) 数据变（进参）—— category 分类名, iconData 图标, color 颜色
/// 2) 行为变（回调）—— onTap
/// 3) 样式变（默认值）—— crossAxisCount 默认 3
class CategoryTile extends StatelessWidget {
  final String category;
  final IconData iconData;
  final Color color;
  final void Function(String) onTap;

  const CategoryTile({
    super.key,
    required this.category,
    required this.iconData,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(category),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconData, color: color, size: 36),
            const SizedBox(height: 8),
            Text(category,
                style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
