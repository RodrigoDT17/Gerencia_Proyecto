import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre LoteModel (Data) y LoteEntity (Domain)
class LoteMapper {
  /// Convierte de Model a Entity
  static LoteEntity toEntity(LoteModel model) {
    return LoteEntity(
      id: model.id,
      codigoLote: model.codigoLote,
      fechaIngreso: model.fechaIngreso,
      cantidadInicial: model.cantidadInicial,
      cantidadActual: model.cantidadActual,
      fechaCaducidad: model.fechaCaducidad,
      origen: model.origen, // Usa el getter que retorna proveedor
      proveedor: model.proveedor,
      loteProveedor: null, // No existe en el backend actual
      precioCompra: model.precioCompra,
      mermas: model.mermas,
      vendidos: model.vendidos,
      activo: model.activo,
      fechaCreacion: model.fechaCreacion,
    );
  }

  /// Convierte de Entity a Model
  static LoteModel toModel(LoteEntity entity) {
    return LoteModel(
      id: entity.id,
      codigoLote: entity.codigoLote,
      fechaIngreso: entity.fechaIngreso,
      cantidadInicial: entity.cantidadInicial,
      cantidadActual: entity.cantidadActual,
      fechaCaducidad: entity.fechaCaducidad,
      proveedor: entity.proveedor,
      precioCompra: entity.precioCompra,
      mermas: entity.mermas,
      vendidos: entity.vendidos,
      fechaCreacion: entity.fechaCreacion,
    );
  }

  /// Convierte lista de Models a lista de Entities
  static List<LoteEntity> toEntityList(List<LoteModel> models) {
    return models.map((model) => toEntity(model)).toList();
  }

  /// Convierte lista de Entities a lista de Models
  static List<LoteModel> toModelList(List<LoteEntity> entities) {
    return entities.map((entity) => toModel(entity)).toList();
  }
}
