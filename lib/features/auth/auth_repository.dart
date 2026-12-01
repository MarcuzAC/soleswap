import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import 'models/user.dart';

/// Repository for authentication.
///
/// The backend (FastAPI) is not yet live. Until it is,
/// [login] and [register] return a mock user so the app flow is testable.
/// Flip [useMock] to false once `/auth/login` and `/auth/register` exist.
class AuthRepository {
  AuthRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;
  static const bool useMock = true;

  Future<User> login({
    required String email,
    required String password,
  }) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (password.length < 6) {
        throw Exception('Invalid email or password.');
      }
      return User(
        id: 'mock-${email.hashCode}',
        email: email,
        name: email.split('@').first,
      );
    }

    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return User.fromJson(res.data['user'] as Map<String, dynamic>);
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (useMock) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters.');
      }
      return User(
        id: 'mock-${email.hashCode}',
        email: email,
        name: name,
      );
    }

    final res = await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    return User.fromJson(res.data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    // Later: POST /auth/logout to invalidate server session.
  }
}
