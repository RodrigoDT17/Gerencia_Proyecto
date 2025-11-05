import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre LoteModel (Data) y LoteEntity (Domain)
class LoteMapper {
  /// Convierte de Model a Entity
  static LoteEntity toEntity(LoteModel model) {
    return LoteEntity(
      id: model.id,
      fechaIngreso: model.fechaIngreso,
      cantidadInicial: model.cantidadInicial,
      cantidadActual: model.cantidadActual,
      fechaCaducidad: model.fechaCaducidad,
      origen: model.origen,
      proveedor: model.proveedor,
      loteProveedor: null, // LoteModel no tiene este campo
      precioCompra: model.precioCompra,
      mermas: model.mermas,
      activo: model.activo,
      fechaCreacion: model.fechaCreacion,
    );
  }

  /// Convierte de Entity a Model
  static LoteModel toModel(LoteEntity entity) {
    return LoteModel(
      id: entity.id,
      fechaIngreso: entity.fechaIngreso,
      cantidadInicial: entity.cantidadInicial,
      cantidadActual: entity.cantidadActual,
      fechaCaducidad: entity.fechaCaducidad,
      origen: entity.origen,
      proveedor: entity.proveedor,
      // loteProveedor no existe en LoteModel
      precioCompra: entity.precioCompra,
      mermas: entity.mermas,
      activo: entity.activo,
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
