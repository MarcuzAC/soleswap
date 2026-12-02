import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/order.dart';
import 'order_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  static const Color _background = Color(0xFFF7F7F5);
  static const Color _border = Color(0xFFEAEAEA);

  static const Map<String, String> _statusLabels = {
    'pending': 'Awaiting delivery',
    'paid': 'Payment received',
    'shipped': 'On the way',
    'delivered': 'Delivered',
    'cancelled': 'Cancelled',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncOrders = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('MY ORDERS'),
        backgroundColor: _background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: asyncOrders.when(
          loading: () => const Center(child: CircularProgressIndicator()),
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
                Text('Could not load orders.', style: AppTextStyles.h3),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(ordersProvider),
                  child: const Text('RETRY'),
                ),
              ],
            ),
          ),
          data: (orders) {
            if (orders.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 55,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No orders yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) =>
                  _OrderCard(order: orders[index]),
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'ORDER ${order.id.substring(0, 8).toUpperCase()}',
                style: AppTextStyles.microCaption.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F2F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  (OrdersScreen._statusLabels[order.status] ?? order.status)
                      .toUpperCase(),
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 4),
          Text(
            order.formattedTotal,
            style: AppTextStyles.h2.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 10),
          for (final item in order.items.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${item.sneaker?.name ?? 'Sneaker'}',
                style: AppTextStyles.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}