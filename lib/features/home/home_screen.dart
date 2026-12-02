import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/sneaker.dart';
import '../../shared/widgets/category_item.dart';
import '../../shared/widgets/section_heading.dart';
import '../../shared/widgets/sneaker_card.dart';
import '../sneakers/sneaker_provider.dart';

class HomeScreen extends ConsumerWidget {
  final Set<String> favourites;
  final Function(String) onFavourite;
  final VoidCallback onExplore;
  final Function(Sneaker) onProductTap;

  const HomeScreen({
    super.key,
    required this.favourites,
    required this.onFavourite,
    required this.onExplore,
    required this.onProductTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSneakers = ref.watch(sneakersProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(sneakersProvider.future),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandBar(),
                    const SizedBox(height: 28),
                    _buildHero(),
                    const SizedBox(height: 24),
                    _PromoBanner(onExplore: onExplore),
                    const SizedBox(height: 30),
                    const SectionHeading(title: 'SHOP BY BRAND'),
                    const SizedBox(height: 16),
                    _buildCategories(),
                    const SizedBox(height: 30),
                    SectionHeading(
                      title: 'LATEST ARRIVALS',
                      action: 'See all',
                      onTap: onExplore,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            asyncSneakers.when(
              loading: () => _loadingSliver(),
              error: (err, _) => _errorSliver(context, ref, err.toString()),
              data: (sneakers) {
                if (sneakers.isEmpty) return _emptySliver();
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final sneaker = sneakers[index];
                        return SneakerCard(
                          sneaker: sneaker,
                          isFavourite: favourites.contains(sneaker.id),
                          onFavourite: () => onFavourite(sneaker.id),
                          onTap: () => onProductTap(sneaker),
                        );
                      },
                      childCount: sneakers.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.66,
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandBar() {
    return Row(
      children: [
        const Icon(Icons.shopping_bag_outlined, size: 26),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'SOLE',
                style: AppTextStyles.h2.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.5,
                  fontSize: 20,
                ),
              ),
              TextSpan(
                text: 'SWAP',
                style: AppTextStyles.h2.copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: 2.5,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _IconButton(
          icon: Icons.notifications_none_rounded,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FIND YOUR NEXT',
          style: AppTextStyles.h1.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: AppColors.secondaryText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'PAIR.',
          style: AppTextStyles.display.copyWith(
            fontSize: 52,
            height: 1.0,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Original sneakers. Pre-loved. Better prices.',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          CategoryItem(title: 'Jordan', icon: Icons.bolt_rounded),
          CategoryItem(title: 'Nike', icon: Icons.directions_run_rounded),
          CategoryItem(title: 'Adidas', icon: Icons.sports_soccer_rounded),
          CategoryItem(title: 'Puma', icon: Icons.flash_on_rounded),
          CategoryItem(title: 'Other', icon: Icons.grid_view_rounded),
        ],
      ),
    );
  }

  Widget _loadingSliver() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => const _SkeletonCard(),
          childCount: 6,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 20,
          crossAxisSpacing: 14,
          childAspectRatio: 0.66,
        ),
      ),
    );
  }

  Widget _errorSliver(
    BuildContext context,
    WidgetRef ref,
    String message,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            Text(
              'Could not load sneakers.',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => ref.invalidate(sneakersProvider),
              child: const Text('RETRY'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptySliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 40,
        ),
        child: Column(
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            Text(
              'No sneakers yet.',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Check back soon.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 40,
          width: 40,
          child: Icon(icon, size: 20, color: AppColors.primaryText),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Container(
          height: 8,
          width: 40,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 10,
          width: 100,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 10,
          width: 60,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  final VoidCallback onExplore;

  const _PromoBanner({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'AUTHENTICITY CHECKED',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'YOUR KICKS.\nYOUR CULTURE.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Discover original sneakers from sellers across Malawi.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: onExplore,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'EXPLORE SNEAKERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
