import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/review.dart';

class ReviewRepository {
  ReviewRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<Review> submit({
    required String sneakerId,
    required String orderItemId,
    required int rating,
    required String comment,
  }) async {
    final res = await _dio.post('/reviews', data: {
      'sneaker_id': sneakerId,
      'order_item_id': orderItemId,
      'rating': rating,
      'comment': comment,
    });
    return Review.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ReviewPage> list(
    String sneakerId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await _dio.get(
      '/reviews/$sneakerId',
      queryParameters: {'limit': limit, 'offset': offset},
    );
    return ReviewPage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ReviewSummary> summary(String sneakerId) async {
    final res = await _dio.get('/reviews/$sneakerId/summary');
    return ReviewSummary.fromJson(res.data as Map<String, dynamic>);
  }
}