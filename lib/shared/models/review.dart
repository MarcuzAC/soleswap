class Review {
  final String id;
  final String sneakerId;
  final String userId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.sneakerId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        sneakerId: json['sneaker_id'] as String,
        userId: json['user_id'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class ReviewSummary {
  final String sneakerId;
  final double averageRating;
  final int reviewCount;

  const ReviewSummary({
    required this.sneakerId,
    required this.averageRating,
    required this.reviewCount,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) => ReviewSummary(
        sneakerId: json['sneaker_id'] as String,
        averageRating: (json['average_rating'] as num).toDouble(),
        reviewCount: json['review_count'] as int,
      );

  static ReviewSummary empty(String sneakerId) => ReviewSummary(
        sneakerId: sneakerId,
        averageRating: 0,
        reviewCount: 0,
      );
}

class ReviewPage {
  final List<Review> items;
  final int limit;
  final int offset;
  final int total;

  const ReviewPage({
    required this.items,
    required this.limit,
    required this.offset,
    required this.total,
  });

  factory ReviewPage.fromJson(Map<String, dynamic> json) => ReviewPage(
        items: (json['items'] as List)
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList(),
        limit: json['limit'] as int,
        offset: json['offset'] as int,
        total: json['total'] as int,
      );
}