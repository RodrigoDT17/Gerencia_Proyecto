import '../../../data/repositories/repositories.dart';

/// Caso de uso: Marcar Alerta como Atendida
/// Marca una alerta específica como atendida por el usuario
class MarcarAlertaAtendidaUseCase {
  final AlertaRepository _alertaRepository;

  MarcarAlertaAtendidaUseCase(this._alertaRepository);

  /// Ejecuta el marcado de alerta como atendida
  Future<bool> execute(int alertaId) async {
    try {
      return await _alertaRepository.marcarAtendida(alertaId);
    } catch (e) {
      return false;
    }
  }
}
