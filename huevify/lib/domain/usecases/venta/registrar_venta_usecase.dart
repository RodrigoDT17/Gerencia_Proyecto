import '../../../data/repositories/repositories.dart';
import '../../../data/models/models.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Registrar Venta
/// Registra una nueva venta de huevos con descuento FIFO automático
class RegistrarVentaUseCase {
  final VentaRepository _ventaRepository;
  final LoteRepository _loteRepository;

  RegistrarVentaUseCase(this._ventaRepository, this._loteRepository);

  /// Ejecuta el registro de venta
  Future<RegistrarVentaResult> execute({
    required int loteId,
    required int usuarioId,
    required int cantidad,
    required String tipoVenta,
    required double precioUnitario,
    String? cliente,
  }) async {
    // Validaciones de negocio
    if (cantidad <= 0) {
      return RegistrarVentaResult(
        success: false,
        error: 'La cantidad debe ser mayor a 0',
      );
    }

    if (!_esTipoVentaValido(tipoVenta)) {
      return RegistrarVentaResult(
        success: false,
        error: 'Tipo de venta inválido. Debe ser mayorista o minorista',
      );
    }

    if (precioUnitario <= 0) {
      return RegistrarVentaResult(
        success: false,
        error: 'El precio unitario debe ser mayor a 0',
      );
    }

    // Verificar que hay stock suficiente
    try {
      final stockTotal = await _loteRepository.getStockTotal();
      if (stockTotal < cantidad) {
        return RegistrarVentaResult(
          success: false,
          error:
              'Stock insuficiente. Disponible: $stockTotal, Solicitado: $cantidad',
        );
      }
    } catch (e) {
      return RegistrarVentaResult(
        success: false,
        error: 'Error al verificar stock: ${e.toString()}',
      );
    }

    try {
      // Obtener información del lote para el costo
      final lote = await _loteRepository.getLoteById(loteId);
      final costoUnitario = lote?.precioCompra;

      final precioTotal = cantidad * precioUnitario;

      // Crear el modelo
      final ventaModel = VentaModel(
        loteId: loteId,
        usuarioId: usuarioId,
        cantidad: cantidad,
        tipoVenta: tipoVenta,
        precioUnitario: precioUnitario,
        precioTotal: precioTotal,
        costoUnitario: costoUnitario,
        cliente: cliente,
        fechaVenta: DateTime.now(),
        anulada: false,
        fechaCreacion: DateTime.now(),
      );

      // Llamar al repositorio (backend aplicará FIFO automáticamente)
      final createdModel = await _ventaRepository.registrarVenta(ventaModel);

      if (createdModel != null) {
        final ventaEntity = VentaMapper.toEntity(createdModel);
        return RegistrarVentaResult(success: true, venta: ventaEntity);
      } else {
        return RegistrarVentaResult(
          success: false,
          error: 'No se pudo registrar la venta',
        );
      }
    } catch (e) {
      return RegistrarVentaResult(
        success: false,
        error: 'Error al registrar venta: ${e.toString()}',
      );
    }
  }

  bool _esTipoVentaValido(String tipo) {
    return ['mayorista', 'minorista'].contains(tipo.toLowerCase());
  }
}

/// Resultado del caso de uso RegistrarVenta
class RegistrarVentaResult {
  final bool success;
  final VentaEntity? venta;
  final String? error;

  RegistrarVentaResult({required this.success, this.venta, this.error});

  bool get isSuccess => success;
  bool get hasError => error != null;
}
