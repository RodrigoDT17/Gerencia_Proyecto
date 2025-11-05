import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Get Current User
/// Obtiene el usuario actualmente autenticado
class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase(this._authRepository);

  /// Ejecuta la obtención del usuario actual
  /// Retorna null si no hay usuario autenticado
  Future<UserEntity?> execute() async {
    try {
      final userModel = await _authRepository.getCurrentUser();

      if (userModel != null) {
        return UserMapper.toEntity(userModel);
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
