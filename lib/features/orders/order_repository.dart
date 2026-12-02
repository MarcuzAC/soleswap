import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/order.dart';

class OrderRepository {
  OrderRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<Order>> list() async {
    final res = await _dio.get('/orders');
    final data = res.data as List<dynamic>;
    return data
        .map((json) => Order.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getById(String id) async {
    final res = await _dio.get('/orders/$id');
    return Order.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> create({required List<String> sneakerIds}) async {
    await _dio.post('/orders', data: {
      'items': sneakerIds.map((id) => {'sneaker_id': id}).toList(),
    });
  }
}