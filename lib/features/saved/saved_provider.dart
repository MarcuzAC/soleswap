import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/sneaker.dart';
import 'saved_repository.dart';

final savedRepositoryProvider = Provider<SavedRepository>((ref) {
  return SavedRepository();
});

final savedProvider = FutureProvider<List<Sneaker>>((ref) async {
  return ref.watch(savedRepositoryProvider).list();
});

/// Derived set of saved sneaker ids for O(1) lookup in lists.
final savedIdsProvider = Provider<Set<String>>((ref) {
  final saved = ref.watch(savedProvider);
  return saved.maybeWhen(
    data: (items) => items.map((s) => s.id).toSet(),
    orElse: () => <String>{},
  );
});