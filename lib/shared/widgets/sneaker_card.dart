
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../models/sneaker.dart';

class SneakerCard extends StatelessWidget {
  final Sneaker sneaker;
  final bool isFavourite;
  final VoidCallback onFavourite;
  final VoidCallback onTap;

  const SneakerCard({
    super.key,
    required this.sneaker,
    required this.isFavourite,
    required this.onFavourite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: sneaker.color,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Icon(
                      sneaker.icon,
                      size: 85,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Positioned(
                  left: 9,
                  bottom: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      sneaker.condition.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Text(
            sneaker.brand.toUpperCase(),
            style: AppTextStyles.productBrand,
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  sneaker.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.productName,
                ),
              ),
              GestureDetector(
                onTap: onFavourite,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    isFavourite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavourite
                        ? AppColors.favourite
                        : AppColors.primaryText,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            sneaker.formattedPrice,
            style: AppTextStyles.productPrice,
          ),
        ],
      ),
    );
  }
}
