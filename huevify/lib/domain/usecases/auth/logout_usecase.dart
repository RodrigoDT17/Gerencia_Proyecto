import '../../../data/repositories/repositories.dart';

/// Caso de uso: Logout
/// Cierra la sesión del usuario actual
class LogoutUseCase {
  final AuthRepository _authRepository;

  LogoutUseCase(this._authRepository);

  /// Ejecuta el logout
  Future<bool> execute() async {
    try {
      await _authRepository.logout();
      return true;
    } catch (e) {
      return false;
    }
  }
}
