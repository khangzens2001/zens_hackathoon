import 'package:eat_clean/models/user_model.dart';
import 'package:eat_clean/services/database_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(databaseServiceProvider));
});

final authStateProvider = StateNotifierProvider<AuthStateNotifier, UserModel?>((ref) {
  return AuthStateNotifier(ref.watch(authServiceProvider));
});

class AuthStateNotifier extends StateNotifier<UserModel?> {
  final AuthService _authService;

  AuthStateNotifier(this._authService) : super(null);

  Future<void> login(String username) async {
    final user = await _authService.loginWithUsername(username);
    state = user;
  }

  Future<void> logout() async {
    state = null;
  }

  UserModel? getCurrentUser() => state;
}

class AuthService {
  final DatabaseService _databaseService;

  AuthService(this._databaseService);

  // Login with username - checks if user exists in database
  Future<UserModel?> loginWithUsername(String username) async {
    try {
      final allUsers = await _databaseService.getAllUsers();
      final user = allUsers.firstWhere(
        (u) => u.name.toLowerCase() == username.toLowerCase(),
        orElse: () => throw Exception('User not found'),
      );
      return user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    // No-op for local auth
  }
}
