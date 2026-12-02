import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/cart_item.dart';

class CartRepository {
  CartRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<CartItem>> list() async {
    final res = await _dio.get('/cart');
    final data = res.data as List<dynamic>;
    return data
        .map((json) => CartItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> add(String sneakerId) async {
    await _dio.post('/cart', data: {'sneaker_id': sneakerId});
  }

  Future<void> remove(String sneakerId) async {
    await _dio.delete('/cart/$sneakerId');
  }
}