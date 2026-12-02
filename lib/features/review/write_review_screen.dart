import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/review.dart';
import '../../shared/widgets/star_rating.dart';
import 'review_provider.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  final String orderItemId;
  final String sneakerId;
  final String sneakerName;
  final String? sneakerImageUrl;

  const WriteReviewScreen({
    super.key,
    required this.orderItemId,
    required this.sneakerId,
    required this.sneakerName,
    this.sneakerImageUrl,
  });

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  int _rating = 0;
  final _controller = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (_rating == 0) {
      setState(() => _error = 'Please select a star rating.');
      return;
    }
    final comment = _controller.text.trim();
    if (comment.isEmpty) {
      setState(() => _error = 'Please write a short review.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final review = await ref.read(reviewRepositoryProvider).submit(
            sneakerId: widget.sneakerId,
            orderItemId: widget.orderItemId,
            rating: _rating,
            comment: comment,
          );

      await ref
          .read(reviewedItemsProvider.notifier)
          .markReviewed(widget.orderItemId);

      // Invalidate sneaker detail reviews so it refetches next open.
      ref.invalidate(sneakerReviewsProvider(widget.sneakerId));

      if (!mounted) return;
      Navigator.pop<Review>(context, review);
    } on DioException catch (e) {
      final detail = e.response?.data is Map
          ? (e.response!.data['detail'] as String?)
          : null;
      setState(() {
        _submitting = false;
        _error = detail ?? 'Could not submit review. Please try again.';
      });
    } catch (_) {
      setState(() {
        _submitting = false;
        _error = 'Could not submit review. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        title: const Text('WRITE A REVIEW'),
        backgroundColor: const Color(0xFFF7F7F5),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEAEAEA)),
              ),
              child: Row(
                children: [
                  if (widget.sneakerImageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        widget.sneakerImageUrl!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          size: 60,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.sneakerName,
                      style: AppTextStyles.h3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('YOUR RATING',
                style: AppTextStyles.microCaption.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                )),
            const SizedBox(height: 8),
            StarRatingInput(
              value: _rating,
              onChanged: (v) => setState(() => _rating = v),
            ),
            const SizedBox(height: 24),
            Text('YOUR REVIEW',
                style: AppTextStyles.microCaption.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                )),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 6,
              maxLength: 2000,
              decoration: const InputDecoration(
                hintText: 'How was the sneaker? Fit, condition, packaging…',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('SUBMIT REVIEW'),
            ),
          ],
        ),
      ),
    );
  }
}