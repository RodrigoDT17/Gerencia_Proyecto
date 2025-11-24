import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Get Configuración
/// Obtiene la configuración actual del sistema
class GetConfiguracionUseCase {
  final ConfiguracionRepository _configuracionRepository;

  GetConfiguracionUseCase(this._configuracionRepository);

  /// Ejecuta la obtención de configuración
  Future<ConfiguracionEntity?> execute() async {
    try {
      final configModel = await _configuracionRepository.getConfiguracion();

      if (configModel != null) {
        return ConfiguracionMapper.toEntity(configModel);
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
