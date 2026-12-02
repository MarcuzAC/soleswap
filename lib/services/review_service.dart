import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review.dart';

class ReviewException implements Exception {
  final int statusCode;
  final String message;
  ReviewException(this.statusCode, this.message);
  @override
  String toString() => message;
}

class ReviewService {
  final String baseUrl;
  final Future<String?> Function() getToken;
  final http.Client _client;

  ReviewService({
    required this.baseUrl,
    required this.getToken,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token == null) {
        throw ReviewException(401, 'You must be signed in.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Review> submit({
    required String sneakerId,
    required String orderItemId,
    required int rating,
    required String comment,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/reviews'),
      headers: await _headers(auth: true),
      body: jsonEncode({
        'sneaker_id': sneakerId,
        'order_item_id': orderItemId,
        'rating': rating,
        'comment': comment,
      }),
    );

    if (response.statusCode == 201) {
      return Review.fromJson(jsonDecode(response.body));
    }
    throw _mapError(response);
  }

  Future<ReviewPage> list(
    String sneakerId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final uri = Uri.parse('$baseUrl/reviews/$sneakerId').replace(
      queryParameters: {'limit': '$limit', 'offset': '$offset'},
    );
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode == 200) {
      return ReviewPage.fromJson(jsonDecode(response.body));
    }
    throw _mapError(response);
  }

  Future<ReviewSummary> summary(String sneakerId) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/reviews/$sneakerId/summary'),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return ReviewSummary.fromJson(jsonDecode(response.body));
    }
    throw _mapError(response);
  }

  ReviewException _mapError(http.Response response) {
    String message;
    try {
      final body = jsonDecode(response.body);
      message = (body is Map && body['detail'] is String)
          ? body['detail'] as String
          : 'Request failed (${response.statusCode}).';
    } catch (_) {
      message = 'Request failed (${response.statusCode}).';
    }
    return ReviewException(response.statusCode, message);
  }
}