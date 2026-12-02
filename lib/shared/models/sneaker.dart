import 'package:flutter/material.dart';

class SneakerImage {
  final String path;
  final int sortOrder;

  const SneakerImage({required this.path, required this.sortOrder});

  factory SneakerImage.fromJson(Map<String, dynamic> json) {
    return SneakerImage(
      path: json['path'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

class Sneaker {
  final String id;
  final String name;
  final String brand;
  final String size;
  final String condition;
  final int priceMwk;
  final List<SneakerImage> images;

  const Sneaker({
    required this.id,
    required this.name,
    required this.brand,
    required this.size,
    required this.condition,
    required this.priceMwk,
    this.images = const [],
  });

  factory Sneaker.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? [];
    final parsed = rawImages
        .map((e) => SneakerImage.fromJson(e as Map<String, dynamic>))
        .toList();

    // Fallback: if no images in the relation but image_path is set,
    // treat it as a single image.
    final singlePath = json['image_path'] as String?;
    final images = parsed.isNotEmpty
        ? parsed
        : (singlePath != null && singlePath.isNotEmpty)
            ? [SneakerImage(path: singlePath, sortOrder: 0)]
            : <SneakerImage>[];

    return Sneaker(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      size: json['size'] as String,
      condition: json['condition'] as String,
      priceMwk: json['price_mwk'] as int,
      images: images,
    );
  }

  bool get hasImages => images.isNotEmpty;

  String get formattedPrice {
    final s = priceMwk.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return 'MK ${buffer.toString()}';
  }

  Color get color {
    const palette = [
      Color(0xFFE7E0DA),
      Color(0xFFE4E3DB),
      Color(0xFFE2E5E7),
      Color(0xFFE8E0D6),
      Color(0xFFE9E9E9),
      Color(0xFFE5E0DA),
    ];
    return palette[id.hashCode.abs() % palette.length];
  }

  IconData get icon => Icons.directions_run_rounded;
}