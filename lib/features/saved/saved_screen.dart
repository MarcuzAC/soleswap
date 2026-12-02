import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/sneaker.dart';
import '../../shared/widgets/sneaker_card.dart';
import '../sneakers/sneaker_provider.dart';

class SavedScreen extends ConsumerWidget {
  final Set<String> favourites;
  final Function(String) onFavourite;
  final Function(Sneaker) onProductTap;

  const SavedScreen({
    super.key,
    required this.favourites,
    required this.onFavourite,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSneakers = ref.watch(sneakersProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUR SAVED PAIRS', style: AppTextStyles.h1),
            const SizedBox(height: 20),
            Expanded(
              child: asyncSneakers.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (err, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 48,
                        color: AppColors.muted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Could not load saved items.',
                        style: AppTextStyles.h3,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () =>
                            ref.invalidate(sneakersProvider),
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ),
                data: (all) {
                  final saved = all
                      .where((s) => favourites.contains(s.id))
                      .toList();

                  if (saved.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 55,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No saved sneakers yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    itemCount: saved.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final sneaker = saved[index];
                      return SneakerCard(
                        sneaker: sneaker,
                        isFavourite: true,
                        onFavourite: () => onFavourite(sneaker.id),
                        onTap: () => onProductTap(sneaker),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
