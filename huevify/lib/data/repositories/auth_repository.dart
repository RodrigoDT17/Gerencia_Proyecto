import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/constants.dart';

/// Repositorio para operaciones de autenticación
class AuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthRepository({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // ========== LOGIN ==========

  /// Inicia sesión con email y contraseña
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        body: {'email': email, 'password': password},
        requiresAuth: false,
      );

      if (response.isSuccess) {
        final userData = response.data;
        final user = UserModel.fromJson(userData['user']);
        final token = userData['token'] as String;

        // Guardar token y datos del usuario
        await _storageService.saveAuthToken(token);
        await _storageService.saveUserData(user.toJson());

        // Establecer token en el servicio API
        _apiService.setAuthToken(token);

        return AuthResult.success(user: user, token: token);
      } else {
        return AuthResult.error(response.error ?? 'Error al iniciar sesión');
      }
    } catch (e) {
      return AuthResult.error('Error inesperado: $e');
    }
  }

  // ========== REGISTRO ==========

  /// Registra un nuevo usuario
  Future<AuthResult> register({
    required String nombre,
    required String email,
    required String password,
    required String rol,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.register,
        body: {
          'nombre': nombre,
          'email': email,
          'password': password,
          'rol': rol,
        },
        requiresAuth: false,
      );

      if (response.isSuccess) {
        final userData = response.data;
        final user = UserModel.fromJson(userData['user']);
        final token = userData['token'] as String;

        // Guardar token y datos del usuario
        await _storageService.saveAuthToken(token);
        await _storageService.saveUserData(user.toJson());

        // Establecer token en el servicio API
        _apiService.setAuthToken(token);

        return AuthResult.success(user: user, token: token);
      } else {
        return AuthResult.error(response.error ?? 'Error al registrar usuario');
      }
    } catch (e) {
      return AuthResult.error('Error inesperado: $e');
    }
  }

  // ========== LOGOUT ==========

  /// Cierra sesión del usuario actual
  Future<bool> logout() async {
    try {
      // Llamar endpoint de logout (opcional)
      await _apiService.post(ApiConstants.logout);

      // Limpiar datos locales
      await _storageService.logout();
      _apiService.clearAuthToken();

      return true;
    } catch (e) {
      // Aunque falle el endpoint, limpiar localmente
      await _storageService.logout();
      _apiService.clearAuthToken();
      return true;
    }
  }

  // ========== VALIDACIÓN DE SESIÓN ==========

  /// Verifica si hay una sesión activa
  bool isAuthenticated() {
    return _storageService.isAuthenticated();
  }

  /// Obtiene el usuario actual desde el storage
  UserModel? getCurrentUser() {
    final userData = _storageService.getUserData();
    if (userData == null) return null;

    try {
      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  /// Obtiene el token actual
  String? getAuthToken() {
    return _storageService.getAuthToken();
  }

  /// Valida el token actual con el servidor
  Future<bool> validateToken() async {
    try {
      final response = await _apiService.get(
        ApiConstants.validateToken,
        requiresAuth: true,
      );

      return response.isSuccess;
    } catch (e) {
      return false;
    }
  }

  // ========== REFRESH TOKEN ==========

  /// Refresca el token de autenticación
  Future<String?> refreshToken() async {
    try {
      final response = await _apiService.post(
        ApiConstants.refreshToken,
        requiresAuth: true,
      );

      if (response.isSuccess) {
        final newToken = response.data['token'] as String;
        await _storageService.saveAuthToken(newToken);
        _apiService.setAuthToken(newToken);
        return newToken;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // ========== RESTAURAR SESIÓN ==========

  /// Restaura la sesión desde el almacenamiento local
  Future<UserModel?> restoreSession() async {
    try {
      final token = _storageService.getAuthToken();
      if (token == null) return null;

      // Establecer token en el servicio API
      _apiService.setAuthToken(token);

      // Validar que el token aún sea válido
      final isValid = await validateToken();
      if (!isValid) {
        await logout();
        return null;
      }

      // Retornar usuario almacenado
      return getCurrentUser();
    } catch (e) {
      return null;
    }
  }
}

/// Clase para encapsular resultados de autenticación
class AuthResult {
  final bool success;
  final UserModel? user;
  final String? token;
  final String? error;

  AuthResult({required this.success, this.user, this.token, this.error});

  factory AuthResult.success({required UserModel user, required String token}) {
    return AuthResult(success: true, user: user, token: token);
  }

  factory AuthResult.error(String error) {
    return AuthResult(success: false, error: error);
  }

  bool get isSuccess => success;
  bool get isError => !success;
}
