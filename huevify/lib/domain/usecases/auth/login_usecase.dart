import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Login
/// Inicia sesión de un usuario con email y contraseña
class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase(this._authRepository);

  /// Ejecuta el login
  /// Retorna la entidad del usuario si es exitoso, null si falla
  Future<LoginResult> execute({
    required String email,
    required String password,
  }) async {
    // Validar que los campos no estén vacíos
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return LoginResult(
        success: false,
        error: 'Email y contraseña son requeridos',
      );
    }

    // Validar formato de email básico
    if (!_isValidEmail(email)) {
      return LoginResult(success: false, error: 'Email inválido');
    }

    try {
      // Llamar al repositorio
      final result = await _authRepository.login(
        email: email,
        password: password,
      );

      if (result.isSuccess && result.user != null) {
        // Convertir Model a Entity
        final userEntity = UserMapper.toEntity(result.user!);

        return LoginResult(
          success: true,
          user: userEntity,
          token: result.token,
        );
      } else {
        return LoginResult(
          success: false,
          error: result.error ?? 'Error desconocido al iniciar sesión',
        );
      }
    } catch (e) {
      return LoginResult(
        success: false,
        error: 'Error inesperado: ${e.toString()}',
      );
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

/// Resultado del caso de uso Login
class LoginResult {
  final bool success;
  final UserEntity? user;
  final String? token;
  final String? error;

  LoginResult({required this.success, this.user, this.token, this.error});

  bool get isSuccess => success;
  bool get hasError => error != null;
}
