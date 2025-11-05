import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/usecases.dart';

/// Provider para gestión de autenticación
/// Maneja el estado de sesión del usuario
class AuthProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  AuthProvider(
    this._loginUseCase,
    this._logoutUseCase,
    this._getCurrentUserUseCase,
  );

  // Estado
  UserEntity? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  // Getters
  UserEntity? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isVendedor => _currentUser?.isVendedor ?? false;

  /// Inicializa el provider restaurando la sesión
  Future<void> init() async {
    await _restoreSession();
  }

  /// Restaura la sesión del usuario si existe
  Future<void> _restoreSession() async {
    _setLoading(true);
    try {
      final user = await _getCurrentUserUseCase.execute();
      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Error al restaurar sesión';
    } finally {
      _setLoading(false);
    }
  }

  /// Inicia sesión
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _loginUseCase.execute(
        email: email,
        password: password,
      );

      if (result.isSuccess && result.user != null) {
        _currentUser = result.user;
        _isAuthenticated = true;
        _setLoading(false);
        return true;
      } else {
        _errorMessage = result.error ?? 'Error al iniciar sesión';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error inesperado: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  /// Cierra sesión
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _logoutUseCase.execute();
      _currentUser = null;
      _isAuthenticated = false;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error al cerrar sesión';
    } finally {
      _setLoading(false);
    }
  }

  /// Limpia el mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
