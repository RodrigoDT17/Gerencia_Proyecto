import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre AlertaModel (Data) y AlertaEntity (Domain)
class AlertaMapper {
  /// Convierte de Model a Entity
  static AlertaEntity toEntity(AlertaModel model) {
    return AlertaEntity(
      id: model.id,
      tipo: model.tipo,
      prioridad: model.prioridad,
      mensaje: model.mensaje,
      loteId: model.loteId,
      atendida: model.atendida,
      fechaAtendida: model.fechaAtendida,
      fechaCreacion: model.fechaCreacion,
    );
  }

  /// Convierte de Entity a Model
  static AlertaModel toModel(AlertaEntity entity) {
    return AlertaModel(
      id: entity.id,
      tipo: entity.tipo,
      prioridad: entity.prioridad,
      mensaje: entity.mensaje,
      loteId: entity.loteId,
      atendida: entity.atendida,
      fechaAtendida: entity.fechaAtendida,
      fechaCreacion: entity.fechaCreacion,
    );
  }

  /// Convierte lista de Models a lista de Entities
  static List<AlertaEntity> toEntityList(List<AlertaModel> models) {
    return models.map((model) => toEntity(model)).toList();
  }

  /// Convierte lista de Entities a lista de Models
  static List<AlertaModel> toModelList(List<AlertaEntity> entities) {
    return entities.map((entity) => toModel(entity)).toList();
  }
}
