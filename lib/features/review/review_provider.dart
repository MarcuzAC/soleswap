import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/review.dart';
import 'review_repository.dart';
import 'reviewed_items_store.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

/// Summary + first page for a sneaker's detail screen.
final sneakerReviewsProvider =
    FutureProvider.family<({ReviewSummary summary, ReviewPage page}), String>(
  (ref, sneakerId) async {
    final repo = ref.watch(reviewRepositoryProvider);
    final results = await Future.wait([
      repo.summary(sneakerId),
      repo.list(sneakerId, limit: 5),
    ]);
    return (
      summary: results[0] as ReviewSummary,
      page: results[1] as ReviewPage,
    );
  },
);

/// Which order items this user has already reviewed (client-side cache).
final reviewedItemsProvider =
    AsyncNotifierProvider<ReviewedItemsNotifier, Set<String>>(
  ReviewedItemsNotifier.new,
);

class ReviewedItemsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() => ReviewedItemsStore.load();

  Future<void> markReviewed(String orderItemId) async {
    final current = state.valueOrNull ?? <String>{};
    final updated = {...current, orderItemId};
    state = AsyncData(updated);
    await ReviewedItemsStore.save(updated);
  }
}