import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/sneaker.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Sneaker sneaker;

  const ProductDetailsScreen({super.key, required this.sneaker});

  static const Color _background = Color(0xFFF7F7F5);
  static const Color _border = Color(0xFFEAEAEA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImagePanel(sneaker: sneaker),
                    const SizedBox(height: 24),
                    _BrandLine(brand: sneaker.brand),
                    const SizedBox(height: 6),
                    Text(
                      sneaker.name,
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 26,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _PriceLine(sneaker: sneaker),
                    const SizedBox(height: 24),
                    _SpecsRow(sneaker: sneaker),
                    const SizedBox(height: 24),
                    _AuthenticityNote(),
                  ],
                ),
              ),
            ),
            _BuyBar(
              onBuy: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Checkout will be available soon.'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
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
            icon: Icons.share_outlined,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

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
          child: Icon(icon, size: 16, color: AppColors.primaryText),
        ),
      ),
    );
  }
}

class _ImagePanel extends StatelessWidget {
  final Sneaker sneaker;

  const _ImagePanel({required this.sneaker});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.1,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: sneaker.color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Center(
              child: Icon(
                sneaker.icon,
                size: 160,
                color: Colors.black87,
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

class _PriceLine extends StatelessWidget {
  final Sneaker sneaker;

  const _PriceLine({required this.sneaker});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          sneaker.formattedPrice,
          style: AppTextStyles.h2.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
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
            child: _SpecItem(
              label: 'SIZE',
              value: sneaker.size,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: const Color(0xFFEAEAEA),
          ),
          Expanded(
            child: _SpecItem(
              label: 'CONDITION',
              value: sneaker.condition,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: const Color(0xFFEAEAEA),
          ),
          Expanded(
            child: _SpecItem(
              label: 'BRAND',
              value: sneaker.brand,
            ),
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
      crossAxisAlignment: CrossAxisAlignment.center,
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
  final VoidCallback onBuy;

  const _BuyBar({required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F5),
        border: Border(
          top: BorderSide(color: Color(0xFFEAEAEA)),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          onPressed: onBuy,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'BUY NOW',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}