import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/cart_item.dart';
import 'cart_repository.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

final cartProvider = FutureProvider<List<CartItem>>((ref) async {
  return ref.watch(cartRepositoryProvider).list();
});

/// Derived count for the badge on the cart tab.
final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.maybeWhen(
    data: (items) => items.length,
    orElse: () => 0,
  );
});