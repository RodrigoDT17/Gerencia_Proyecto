import '../../../data/repositories/repositories.dart';

/// Caso de uso: Registrar Merma
/// Registra pérdidas de huevos en un lote específico
class RegistrarMermaUseCase {
  final LoteRepository _loteRepository;

  RegistrarMermaUseCase(this._loteRepository);

  /// Ejecuta el registro de merma
  Future<RegistrarMermaResult> execute({
    required int loteId,
    required int cantidad,
    String? motivo,
  }) async {
    // Validaciones
    if (cantidad <= 0) {
      return RegistrarMermaResult(
        success: false,
        error: 'La cantidad de merma debe ser mayor a 0',
      );
    }

    try {
      final loteActualizado = await _loteRepository.registrarMerma(
        loteId: loteId,
        cantidad: cantidad,
        motivo: motivo ?? 'Sin motivo especificado',
      );

      if (loteActualizado != null) {
        return RegistrarMermaResult(success: true);
      } else {
        return RegistrarMermaResult(
          success: false,
          error: 'No se pudo registrar la merma',
        );
      }
    } catch (e) {
      return RegistrarMermaResult(
        success: false,
        error: 'Error al registrar merma: ${e.toString()}',
      );
    }
  }
}

/// Resultado del caso de uso RegistrarMerma
class RegistrarMermaResult {
  final bool success;
  final String? error;

  RegistrarMermaResult({required this.success, this.error});

  bool get isSuccess => success;
  bool get hasError => error != null;
}
