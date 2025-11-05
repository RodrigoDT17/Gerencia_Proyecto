/// Modelo de datos para Lote de Huevos
/// Representa un conjunto de huevos que ingresan juntos al inventario
class LoteModel {
  final int? id;
  final DateTime fechaIngreso;
  final int cantidadInicial; // Cantidad original al ingresar
  final int cantidadActual; // Stock disponible en tiempo real
  final DateTime fechaCaducidad;
  final String origen; // "Costa", "Sierra", "Selva"
  final String? proveedor;
  final double? precioCompra; // Para cálculo de rentabilidad
  final bool activo; // false cuando se agota o se elimina
  final int mermas; // Pérdidas registradas manualmente
  final DateTime fechaCreacion;

  LoteModel({
    this.id,
    required this.fechaIngreso,
    required this.cantidadInicial,
    required this.cantidadActual,
    required this.fechaCaducidad,
    required this.origen,
    this.proveedor,
    this.precioCompra,
    this.activo = true,
    this.mermas = 0,
    required this.fechaCreacion,
  });

  // Getters útiles
  bool get estaAgotado => cantidadActual <= 0;
  int get cantidadVendida => cantidadInicial - cantidadActual - mermas;
  double get porcentajeDisponible =>
      cantidadInicial > 0 ? (cantidadActual / cantidadInicial) * 100 : 0;
  int get diasParaCaducar => fechaCaducidad.difference(DateTime.now()).inDays;
  bool get estaCaducado => DateTime.now().isAfter(fechaCaducidad);
  bool estaPorCaducar(int diasAlerta) =>
      diasParaCaducar <= diasAlerta && diasParaCaducar > 0;

  // Validar origen
  static bool esOrigenValido(String origen) {
    return ['Costa', 'Sierra', 'Selva'].contains(origen);
  }

  // Convertir desde JSON
  factory LoteModel.fromJson(Map<String, dynamic> json) {
    return LoteModel(
      id: json['id'] as int?,
      fechaIngreso: DateTime.parse(json['fecha_recepcion'] as String),
      cantidadInicial: json['cantidad_inicial'] as int,
      cantidadActual: json['cantidad_actual'] as int,
      fechaCaducidad: DateTime.parse(json['fecha_caducidad'] as String),
      origen: json['proveedor'] as String? ?? 'Desconocido',
      proveedor: json['proveedor'] as String?,
      precioCompra: json['precio_compra'] != null
          ? (json['precio_compra'] as num).toDouble()
          : null,
      activo: true, // El backend no tiene este campo
      mermas: 0, // El backend no tiene este campo directamente
      fechaCreacion: json['fecha_recepcion'] != null
          ? DateTime.parse(json['fecha_recepcion'] as String)
          : DateTime.now(),
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fecha_recepcion': fechaIngreso.toIso8601String(),
      'cantidad_inicial': cantidadInicial,
      'cantidad_actual': cantidadActual,
      'fecha_caducidad': fechaCaducidad.toIso8601String(),
      'proveedor': proveedor,
      'precio_compra': precioCompra,
    };
  }

  // Crear copia con modificaciones
  LoteModel copyWith({
    int? id,
    DateTime? fechaIngreso,
    int? cantidadInicial,
    int? cantidadActual,
    DateTime? fechaCaducidad,
    String? origen,
    String? proveedor,
    double? precioCompra,
    bool? activo,
    int? mermas,
    DateTime? fechaCreacion,
  }) {
    return LoteModel(
      id: id ?? this.id,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      cantidadInicial: cantidadInicial ?? this.cantidadInicial,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      fechaCaducidad: fechaCaducidad ?? this.fechaCaducidad,
      origen: origen ?? this.origen,
      proveedor: proveedor ?? this.proveedor,
      precioCompra: precioCompra ?? this.precioCompra,
      activo: activo ?? this.activo,
      mermas: mermas ?? this.mermas,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return 'LoteModel(id: $id, origen: $origen, actual: $cantidadActual/$cantidadInicial, caducidad: ${fechaCaducidad.toString().split(' ')[0]})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LoteModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
