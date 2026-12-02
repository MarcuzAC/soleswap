
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';
import 'models/user.dart';
import '../cart/cart_provider.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._ref) : super(const AuthState());

  final AuthRepository _repo;
  final Ref _ref;

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final user = await _repo.login(email: email, password: password);

      state = AuthState(user: user);

      _ref.invalidate(cartProvider);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  Future<bool> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final user = await _repo.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      state = AuthState(user: user);

      _ref.invalidate(cartProvider);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();

    state = const AuthState();

    _ref.invalidate(cartProvider);
  }

  String _parseError(Object e) {
    if (e is DioException) {
      final data = e.response?.data;

      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Cannot reach the server. Is the backend running?';
      }
    }

    return e.toString().replaceFirst('Exception: ', '');
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(AuthRepository(), ref);
});
