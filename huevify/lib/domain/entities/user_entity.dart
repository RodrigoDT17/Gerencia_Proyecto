/// Entidad de dominio para Usuario
/// Representa un usuario del sistema con su rol y permisos
class UserEntity {
  final int? id;
  final String email;
  final String nombreCompleto;
  final String rol; // 'administrador' o 'vendedor'
  final bool activo;
  final DateTime fechaCreacion;
  final DateTime? ultimoAcceso;

  const UserEntity({
    this.id,
    required this.email,
    required this.nombreCompleto,
    required this.rol,
    this.activo = true,
    required this.fechaCreacion,
    this.ultimoAcceso,
  });

  /// Verifica si el usuario es administrador
  bool get isAdmin => rol == 'administrador';

  /// Verifica si el usuario es vendedor
  bool get isVendedor => rol == 'vendedor';

  /// Verifica si el usuario está activo
  bool get isActive => activo;

  /// Verifica si el usuario puede eliminar lotes
  bool get canDeleteLotes => isAdmin;

  /// Verifica si el usuario puede anular ventas
  bool get canAnularVentas => isAdmin;

  /// Verifica si el usuario puede modificar configuración
  bool get canModifyConfig => isAdmin;

  /// Verifica si el usuario puede ver reportes
  bool get canViewReportes => true; // Todos pueden ver reportes

  /// Verifica si el usuario puede registrar ventas
  bool get canRegisterVentas => true; // Todos pueden registrar ventas

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id && other.email == email;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode;

  @override
  String toString() {
    return 'UserEntity(id: $id, email: $email, nombreCompleto: $nombreCompleto, rol: $rol)';
  }

  UserEntity copyWith({
    int? id,
    String? email,
    String? nombreCompleto,
    String? rol,
    bool? activo,
    DateTime? fechaCreacion,
    DateTime? ultimoAcceso,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimoAcceso: ultimoAcceso ?? this.ultimoAcceso,
    );
  }
}
