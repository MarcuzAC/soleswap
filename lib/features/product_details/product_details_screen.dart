import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/sneaker.dart';
import '../cart/cart_provider.dart';
import '../cart/cart_repository.dart';
import '../orders/order_provider.dart';
import '../orders/order_repository.dart';
import '../saved/saved_provider.dart';
import '../saved/saved_repository.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Sneaker sneaker;

  const ProductDetailsScreen({super.key, required this.sneaker});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  static const Color _background = Color(0xFFF7F7F5);

  final PageController _pageController = PageController();
  Timer? _autoAdvance;
  int _currentPage = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startAutoAdvance();
  }

  @override
  void dispose() {
    _autoAdvance?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoAdvance() {
    _autoAdvance?.cancel();
    if (widget.sneaker.images.length < 2) return;
    _autoAdvance = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % widget.sneaker.images.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _addToCart() async {
    setState(() => _busy = true);
    try {
      await ref.read(cartRepositoryProvider).add(widget.sneaker.id);
      ref.invalidate(cartProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to cart.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add to cart: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSaved(bool isSaved) async {
    setState(() => _busy = true);
    try {
      final repo = ref.read(savedRepositoryProvider);
      if (isSaved) {
        await repo.unsave(widget.sneaker.id);
      } else {
        await repo.save(widget.sneaker.id);
      }
      ref.invalidate(savedProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update saved: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _buyNow() async {
    setState(() => _busy = true);
    try {
      await ref.read(orderRepositoryProvider).create(
            sneakerIds: [widget.sneaker.id],
          );
      ref.invalidate(ordersProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order placed. Pay on delivery.'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not place order: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedIds = ref.watch(savedIdsProvider);
    final isSaved = savedIds.contains(widget.sneaker.id);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, isSaved),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImageCarousel(
                      sneaker: widget.sneaker,
                      controller: _pageController,
                      currentPage: _currentPage,
                      onPageChanged: (i) =>
                          setState(() => _currentPage = i),
                    ),
                    const SizedBox(height: 24),
                    _BrandLine(brand: widget.sneaker.brand),
                    const SizedBox(height: 6),
                    Text(
                      widget.sneaker.name,
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 26,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.sneaker.formattedPrice,
                      style: AppTextStyles.h2.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _SpecsRow(sneaker: widget.sneaker),
                    const SizedBox(height: 24),
                    const _AuthenticityNote(),
                  ],
                ),
              ),
            ),
            _BuyBar(
              busy: _busy,
              onAddToCart: _addToCart,
              onBuyNow: _buyNow,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isSaved) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 12),
          Text(
            'DETAILS',
            style: AppTextStyles.sectionTitle.copyWith(
              color: AppColors.muted,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          _CircleButton(
            icon: isSaved ? Icons.favorite : Icons.favorite_border,
            iconColor: isSaved ? AppColors.favourite : AppColors.primaryText,
            onTap: _busy ? () {} : () => _toggleSaved(isSaved),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.primaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFEAEAEA)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
      ),
    );
  }
}

class _ImageCarousel extends StatelessWidget {
  final Sneaker sneaker;
  final PageController controller;
  final int currentPage;
  final ValueChanged<int> onPageChanged;

  const _ImageCarousel({
    required this.sneaker,
    required this.controller,
    required this.currentPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            if (sneaker.hasImages)
              PageView.builder(
                controller: controller,
                itemCount: sneaker.images.length,
                onPageChanged: onPageChanged,
                itemBuilder: (context, index) {
                  return Container(
                    color: sneaker.color,
                    child: Image.network(
                      sneaker.images[index].path,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Icon(
                          sneaker.icon,
                          size: 160,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              )
            else
              Container(
                color: sneaker.color,
                child: Center(
                  child: Icon(
                    sneaker.icon,
                    size: 160,
                    color: Colors.black87,
                  ),
                ),
              ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 12),
                    const SizedBox(width: 5),
                    Text(
                      'VERIFIED',
                      style: AppTextStyles.microCaption.copyWith(
                        color: AppColors.primaryText,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  sneaker.condition.toUpperCase(),
                  style: AppTextStyles.microCaption.copyWith(
                    color: AppColors.primaryText,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            if (sneaker.images.length > 1)
              Positioned(
                right: 14,
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${currentPage + 1} / ${sneaker.images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BrandLine extends StatelessWidget {
  final String brand;

  const _BrandLine({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Text(
      brand.toUpperCase(),
      style: AppTextStyles.microCaption.copyWith(
        color: AppColors.muted,
        letterSpacing: 2,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SpecsRow extends StatelessWidget {
  final Sneaker sneaker;

  const _SpecsRow({required this.sneaker});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFEAEAEA)),
          bottom: BorderSide(color: Color(0xFFEAEAEA)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SpecItem(label: 'SIZE', value: sneaker.size),
          ),
          Container(width: 1, height: 32, color: const Color(0xFFEAEAEA)),
          Expanded(
            child: _SpecItem(
              label: 'CONDITION',
              value: sneaker.condition,
            ),
          ),
          Container(width: 1, height: 32, color: const Color(0xFFEAEAEA)),
          Expanded(
            child: _SpecItem(label: 'BRAND', value: sneaker.brand),
          ),
        ],
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.microCaption.copyWith(
            color: AppColors.muted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _AuthenticityNote extends StatelessWidget {
  const _AuthenticityNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F0),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              size: 16,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AUTHENTICITY GUARANTEED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Each pair is reviewed by SoleSwap before it reaches you.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyBar extends StatelessWidget {
  final bool busy;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _BuyBar({
    required this.busy,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F5),
        border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 54,
              child: OutlinedButton(
                onPressed: busy ? null : onAddToCart,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryText,
                  side: const BorderSide(color: Color(0xFFEAEAEA)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_shopping_cart_rounded, size: 17),
                    SizedBox(width: 8),
                    Text(
                      'ADD TO CART',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: busy ? null : onBuyNow,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'BUY NOW',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}