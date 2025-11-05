import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre ConfiguracionModel (Data) y ConfiguracionEntity (Domain)
class ConfiguracionMapper {
  /// Convierte de Model a Entity
  static ConfiguracionEntity toEntity(ConfiguracionModel model) {
    return ConfiguracionEntity(
      id: model.id,
      nombreEmpresa: model.nombreEmpresa,
      stockMinimo: model.stockMinimo,
      diasAlertaCaducidad: model.diasAlertaCaducidad,
      precioMayorista:
          0.45, // Valores por defecto (ConfiguracionModel no tiene estos campos)
      precioMinorista: 0.50,
      notificacionesEmail: false,
      emailNotificaciones: null,
      fechaActualizacion: model.fechaActualizacion,
    );
  }

  /// Convierte de Entity a Model
  static ConfiguracionModel toModel(ConfiguracionEntity entity) {
    return ConfiguracionModel(
      id: entity.id,
      nombreEmpresa: entity.nombreEmpresa,
      stockMinimo: entity.stockMinimo,
      diasAlertaCaducidad: entity.diasAlertaCaducidad,
      // precioMayorista, precioMinorista, notificacionesEmail, emailNotificaciones no existen en ConfiguracionModel
      fechaActualizacion: entity.fechaActualizacion,
    );
  }

  /// Convierte lista de Models a lista de Entities (generalmente es una sola configuración)
  static List<ConfiguracionEntity> toEntityList(
    List<ConfiguracionModel> models,
  ) {
    return models.map((model) => toEntity(model)).toList();
  }

  /// Convierte lista de Entities a lista de Models
  static List<ConfiguracionModel> toModelList(
    List<ConfiguracionEntity> entities,
  ) {
    return entities.map((entity) => toModel(entity)).toList();
  }
}
