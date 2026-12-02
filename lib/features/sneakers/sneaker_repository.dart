import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/sneaker.dart';

class SneakerRepository {
  SneakerRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<Sneaker>> list() async {
    final res = await _dio.get('/sneakers');
    final data = res.data as List<dynamic>;
    return data
        .map((json) => Sneaker.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Sneaker> getById(String id) async {
    final res = await _dio.get('/sneakers/$id');
    return Sneaker.fromJson(res.data as Map<String, dynamic>);
  }
}
