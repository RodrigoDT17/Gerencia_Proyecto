import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Get Alertas Pendientes
/// Obtiene todas las alertas que no han sido atendidas
class GetAlertasPendientesUseCase {
  final AlertaRepository _alertaRepository;

  GetAlertasPendientesUseCase(this._alertaRepository);

  /// Ejecuta la obtención de alertas pendientes
  /// Retorna las alertas ordenadas por prioridad (alta → media → baja)
  Future<List<AlertaEntity>> execute() async {
    try {
      final alertaModels = await _alertaRepository.getAlertasPendientes();
      final alertaEntities = AlertaMapper.toEntityList(alertaModels);

      // Ordenar por prioridad (alta = 1, media = 2, baja = 3)
      alertaEntities.sort((a, b) => a.nivelUrgencia.compareTo(b.nivelUrgencia));

      return alertaEntities;
    } catch (e) {
      return [];
    }
  }
}
