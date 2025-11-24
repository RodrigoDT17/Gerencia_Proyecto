/// Modelo de datos para Usuario
/// Representa un usuario del sistema con sus credenciales y rol
class UserModel {
  final int? id;
  final String nombre;
  final String email;
  final String rol; // "admin" o "vendedor"
  final String? token; // Token de sesión JWT

  UserModel({
    this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    this.token,
  });

  // Getters para facilitar el uso
  String get nombreCompleto => nombre;
  bool get esAdministrador => rol.toLowerCase() == 'admin';
  bool get esVendedor => rol.toLowerCase() == 'vendedor';

  // Convertir desde JSON (API response)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      nombre: json['nombre'] as String,
      email: json['email'] as String,
      rol: json['rol'] as String,
      token: json['token'] as String?,
    );
  }

  // Convertir a JSON (API request)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'rol': rol,
      'token': token,
    };
  }

  // Crear copia con modificaciones
  UserModel copyWith({
    int? id,
    String? nombre,
    String? email,
    String? rol,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      rol: rol ?? this.rol,
      token: token ?? this.token,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, nombre: $nombre, email: $email, rol: $rol)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel && other.id == id && other.email == email;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}
