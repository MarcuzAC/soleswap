import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/star_rating.dart';
import 'review_provider.dart';

class SneakerReviewsSection extends ConsumerWidget {
  final String sneakerId;
  const SneakerReviewsSection({super.key, required this.sneakerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(sneakerReviewsProvider(sneakerId));

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Could not load reviews.'),
      ),
      data: (data) {
        final summary = data.summary;
        final page = data.page;

        if (summary.reviewCount == 0) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text('No reviews yet.', style: AppTextStyles.bodySmall),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  StarRatingDisplay(rating: summary.averageRating, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    summary.averageRating.toStringAsFixed(1),
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(width: 6),
                  Text('(${summary.reviewCount})',
                      style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            ...page.items.map(
              (r) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StarRatingDisplay(rating: r.rating.toDouble()),
                    const SizedBox(height: 4),
                    Text(r.comment, style: AppTextStyles.body),
                    const SizedBox(height: 2),
                    Text(
                      r.createdAt.toLocal().toString().split(' ').first,
                      style: AppTextStyles.microCaption
                          .copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}