import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/sneaker.dart';
import '../../shared/widgets/section_heading.dart';
import '../../shared/widgets/sneaker_card.dart';
import '../sneakers/sneaker_provider.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  final Set<String> favourites;
  final Function(String) onFavourite;
  final Function(Sneaker) onProductTap;

  const ExploreScreen({
    super.key,
    required this.favourites,
    required this.onFavourite,
    required this.onProductTap,
  });

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final asyncSneakers = ref.watch(sneakersProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EXPLORE', style: AppTextStyles.h1),
            const SizedBox(height: 18),
            TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: const InputDecoration(
                hintText: 'Search sneakers, brands...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeading(title: 'AVAILABLE SNEAKERS'),
            const SizedBox(height: 15),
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
                        'Could not load sneakers.',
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
                  final filtered = all.where((s) {
                    return '${s.name} ${s.brand}'
                        .toLowerCase()
                        .contains(search.toLowerCase());
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No sneakers found.'),
                    );
                  }

                  return GridView.builder(
                    itemCount: filtered.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final sneaker = filtered[index];
                      return SneakerCard(
                        sneaker: sneaker,
                        isFavourite:
                            widget.favourites.contains(sneaker.id),
                        onFavourite: () =>
                            widget.onFavourite(sneaker.id),
                        onTap: () => widget.onProductTap(sneaker),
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
