import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre VentaModel (Data) y VentaEntity (Domain)
class VentaMapper {
  /// Convierte de Model a Entity
  static VentaEntity toEntity(VentaModel model) {
    return VentaEntity(
      id: model.id,
      loteId: model.loteId,
      usuarioId: model.usuarioId,
      cantidad: model.cantidad,
      tipoVenta: model.tipoVenta,
      precioUnitario: model.precioUnitario,
      precioTotal: model.precioTotal,
      costoUnitario: model.costoUnitario,
      cliente: model.cliente,
      observaciones: null, // VentaModel no tiene este campo
      fechaVenta: model.fechaVenta,
      anulada: model.anulada,
      motivoAnulacion: null, // VentaModel no tiene este campo
      fechaAnulacion: null, // VentaModel no tiene este campo
      fechaCreacion: model.fechaCreacion,
    );
  }

  /// Convierte de Entity a Model
  static VentaModel toModel(VentaEntity entity) {
    return VentaModel(
      id: entity.id,
      loteId: entity.loteId,
      usuarioId: entity.usuarioId,
      cantidad: entity.cantidad,
      tipoVenta: entity.tipoVenta,
      precioUnitario: entity.precioUnitario,
      precioTotal: entity.precioTotal,
      costoUnitario: entity.costoUnitario,
      cliente: entity.cliente,
      // observaciones, motivoAnulacion, fechaAnulacion no existen en VentaModel
      fechaVenta: entity.fechaVenta,
      anulada: entity.anulada,
      fechaCreacion: entity.fechaCreacion,
    );
  }

  /// Convierte lista de Models a lista de Entities
  static List<VentaEntity> toEntityList(List<VentaModel> models) {
    return models.map((model) => toEntity(model)).toList();
  }

  /// Convierte lista de Entities a lista de Models
  static List<VentaModel> toModelList(List<VentaEntity> entities) {
    return entities.map((entity) => toModel(entity)).toList();
  }
}
