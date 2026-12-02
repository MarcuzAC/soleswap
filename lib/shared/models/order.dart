import 'sneaker.dart';

class OrderItem {
  final String id;
  final int priceMwk;
  final Sneaker? sneaker;

  const OrderItem({
    required this.id,
    required this.priceMwk,
    this.sneaker,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final rawSneaker = json['sneaker'];
    return OrderItem(
      id: json['id'] as String,
      priceMwk: json['price_mwk'] as int,
      sneaker: rawSneaker is Map<String, dynamic>
          ? Sneaker.fromJson(rawSneaker)
          : null,
    );
  }
}

class Order {
  final String id;
  final int totalMwk;
  final String status;
  final DateTime createdAt;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.totalMwk,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return Order(
      id: json['id'] as String,
      totalMwk: json['total_mwk'] as int,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: rawItems
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String get formattedTotal {
    final s = totalMwk.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return 'MK ${buffer.toString()}';
  }

  int get itemCount => items.length;
}