import '../../../data/repositories/repositories.dart';

/// Caso de uso: Update Stock Mínimo
/// Actualiza el umbral de stock mínimo para alertas
class UpdateStockMinimoUseCase {
  final ConfiguracionRepository _configuracionRepository;

  UpdateStockMinimoUseCase(this._configuracionRepository);

  /// Ejecuta la actualización del stock mínimo
  Future<UpdateStockMinimoResult> execute(int nuevoStockMinimo) async {
    // Validaciones
    if (nuevoStockMinimo <= 0) {
      return UpdateStockMinimoResult(
        success: false,
        error: 'El stock mínimo debe ser mayor a 0',
      );
    }

    if (nuevoStockMinimo > 1000) {
      return UpdateStockMinimoResult(
        success: false,
        error: 'El stock mínimo no puede ser mayor a 1000',
      );
    }

    try {
      await _configuracionRepository.updateStockMinimo(nuevoStockMinimo);
      return UpdateStockMinimoResult(success: true);
    } catch (e) {
      return UpdateStockMinimoResult(
        success: false,
        error: 'Error al actualizar stock mínimo: ${e.toString()}',
      );
    }
  }
}

/// Resultado del caso de uso UpdateStockMinimo
class UpdateStockMinimoResult {
  final bool success;
  final String? error;

  UpdateStockMinimoResult({required this.success, this.error});

  bool get isSuccess => success;
  bool get hasError => error != null;
}
