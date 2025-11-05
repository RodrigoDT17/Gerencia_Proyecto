import '../../data/models/models.dart';
import '../entities/entities.dart';

/// Mapper para convertir entre UserModel (Data) y UserEntity (Domain)
class UserMapper {
  /// Convierte de Model a Entity
  static UserEntity toEntity(UserModel model) {
    return UserEntity(
      id: model.id,
      email: model.email,
      nombreCompleto: model.nombreCompleto, // Solo el nombre
      rol: model.rol,
      activo: true, // Valor por defecto ya que el backend no lo envía
      fechaCreacion: DateTime.now(), // Valor por defecto
      ultimoAcceso: null, // UserModel no tiene este campo
    );
  }

  /// Convierte de Entity a Model
  static UserModel toModel(UserEntity entity) {
    return UserModel(
      id: entity.id,
      nombre: entity.nombreCompleto,
      email: entity.email,
      rol: entity.rol,
      token: null, // No incluimos el token al convertir de Entity
    );
  }

  /// Convierte lista de Models a lista de Entities
  static List<UserEntity> toEntityList(List<UserModel> models) {
    return models.map((model) => toEntity(model)).toList();
  }

  /// Convierte lista de Entities a lista de Models
  static List<UserModel> toModelList(List<UserEntity> entities) {
    return entities.map((entity) => toModel(entity)).toList();
  }
}
