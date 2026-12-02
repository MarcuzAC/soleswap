import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/sneaker.dart';

class SavedRepository {
  SavedRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<Sneaker>> list() async {
    final res = await _dio.get('/saved');
    final data = res.data as List<dynamic>;
    return data.map((json) {
      final map = json as Map<String, dynamic>;
      return Sneaker.fromJson(map['sneaker'] as Map<String, dynamic>);
    }).toList();
  }

  Future<void> save(String sneakerId) async {
    await _dio.post('/saved', data: {'sneaker_id': sneakerId});
  }

  Future<void> unsave(String sneakerId) async {
    await _dio.delete('/saved/$sneakerId');
  }
}