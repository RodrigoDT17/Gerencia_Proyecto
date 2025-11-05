import '../../../data/repositories/repositories.dart';
import '../../../data/models/models.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Crear Lote
/// Registra un nuevo lote de huevos en el inventario
class CrearLoteUseCase {
  final LoteRepository _loteRepository;

  CrearLoteUseCase(this._loteRepository);

  /// Ejecuta la creación del lote
  Future<CrearLoteResult> execute({
    required DateTime fechaIngreso,
    required int cantidadInicial,
    required DateTime fechaCaducidad,
    required String origen,
    String? proveedor,
    double? precioCompra,
  }) async {
    // Validaciones de negocio
    if (cantidadInicial <= 0) {
      return CrearLoteResult(
        success: false,
        error: 'La cantidad debe ser mayor a 0',
      );
    }

    if (fechaCaducidad.isBefore(DateTime.now())) {
      return CrearLoteResult(
        success: false,
        error: 'La fecha de caducidad no puede ser en el pasado',
      );
    }

    if (!_esOrigenValido(origen)) {
      return CrearLoteResult(
        success: false,
        error: 'Origen inválido. Debe ser Costa, Sierra o Selva',
      );
    }

    try {
      // Crear el modelo
      final loteModel = LoteModel(
        fechaIngreso: fechaIngreso,
        cantidadInicial: cantidadInicial,
        cantidadActual: cantidadInicial, // Inicia con todo el stock
        fechaCaducidad: fechaCaducidad,
        origen: origen,
        proveedor: proveedor,
        precioCompra: precioCompra,
        activo: true,
        mermas: 0,
        fechaCreacion: DateTime.now(),
      );

      // Llamar al repositorio
      final createdModel = await _loteRepository.createLote(loteModel);

      if (createdModel != null) {
        final loteEntity = LoteMapper.toEntity(createdModel);
        return CrearLoteResult(success: true, lote: loteEntity);
      } else {
        return CrearLoteResult(
          success: false,
          error: 'No se pudo crear el lote',
        );
      }
    } catch (e) {
      return CrearLoteResult(
        success: false,
        error: 'Error al crear lote: ${e.toString()}',
      );
    }
  }

  bool _esOrigenValido(String origen) {
    return ['Costa', 'Sierra', 'Selva'].contains(origen.trim());
  }
}

/// Resultado del caso de uso CrearLote
class CrearLoteResult {
  final bool success;
  final LoteEntity? lote;
  final String? error;

  CrearLoteResult({required this.success, this.lote, this.error});

  bool get isSuccess => success;
  bool get hasError => error != null;
}
