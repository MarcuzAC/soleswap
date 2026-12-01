import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CategoryItem extends StatelessWidget {
  final String title;
  final IconData icon;

  const CategoryItem({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      margin: const EdgeInsets.only(right: 13),
      child: Column(
        children: [
          Container(
            height: 57,
            width: 57,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(icon, size: 27),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
