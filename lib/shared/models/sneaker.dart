import 'package:flutter/material.dart';

class Sneaker {
  final String id;
  final String name;
  final String brand;
  final String size;
  final String condition;
  final int priceMwk;
  final Color color;
  final IconData icon;

  const Sneaker({
    required this.id,
    required this.name,
    required this.brand,
    required this.size,
    required this.condition,
    required this.priceMwk,
    required this.color,
    this.icon = Icons.directions_run_rounded,
  });

  String get formattedPrice {
    final s = priceMwk.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return 'MK ${buffer.toString()}';
  }

  static const List<Sneaker> mockCatalogue = [
    Sneaker(
      id: '1',
      name: 'Air Jordan 1 Retro',
      brand: 'Jordan',
      size: '42',
      condition: 'Like New',
      priceMwk: 120000,
      color: Color(0xFFE7E0DA),
    ),
    Sneaker(
      id: '2',
      name: 'Yeezy Boost 350',
      brand: 'Adidas',
      size: '43',
      condition: 'Good',
      priceMwk: 95000,
      color: Color(0xFFE4E3DB),
    ),
    Sneaker(
      id: '3',
      name: 'Air Force 1 White',
      brand: 'Nike',
      size: '41',
      condition: 'Like New',
      priceMwk: 85000,
      color: Color(0xFFE2E5E7),
    ),
    Sneaker(
      id: '4',
      name: 'Adidas Samba OG',
      brand: 'Adidas',
      size: '40',
      condition: 'Good',
      priceMwk: 75000,
      color: Color(0xFFE8E0D6),
    ),
    Sneaker(
      id: '5',
      name: 'Nike Dunk Low Panda',
      brand: 'Nike',
      size: '42',
      condition: 'Like New',
      priceMwk: 110000,
      color: Color(0xFFE9E9E9),
    ),
    Sneaker(
      id: '6',
      name: 'New Balance 550',
      brand: 'New Balance',
      size: '41',
      condition: 'Good',
      priceMwk: 92000,
      color: Color(0xFFE5E0DA),
    ),
  ];
}
