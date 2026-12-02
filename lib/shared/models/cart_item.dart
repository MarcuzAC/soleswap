import 'sneaker.dart';

class CartItem {
  final String id;
  final Sneaker sneaker;

  const CartItem({required this.id, required this.sneaker});

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      sneaker: Sneaker.fromJson(json['sneaker'] as Map<String, dynamic>),
    );
  }

  int get priceMwk => sneaker.priceMwk;
}