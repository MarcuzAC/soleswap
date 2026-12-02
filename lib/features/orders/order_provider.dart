import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/order.dart';
import 'order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  return ref.watch(orderRepositoryProvider).list();
});