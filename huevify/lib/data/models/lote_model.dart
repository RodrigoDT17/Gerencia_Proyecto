/// Modelo de datos para Lote de Huevos
/// Representa un conjunto de huevos que ingresan juntos al inventario
class LoteModel {
  final int? id;
  final String? codigoLote; // Código único del lote (ej: LOTE-2025-001)
  final DateTime fechaIngreso;
  final int cantidadInicial; // Cantidad original al ingresar
  final int cantidadActual; // Stock disponible en tiempo real
  final DateTime fechaCaducidad;
  final String? proveedor; // Nombre del proveedor (ej: "Granja San Juan")
  final double? precioCompra; // Para cálculo de rentabilidad
  final double? precioVentaMayorista;
  final double? precioVentaMinorista;
  final int stockMinimo;
  final int mermas; // Pérdidas registradas manualmente
  final int vendidos; // Cantidad vendida
  final DateTime fechaCreacion;

  LoteModel({
    this.id,
    this.codigoLote,
    required this.fechaIngreso,
    required this.cantidadInicial,
    required this.cantidadActual,
    required this.fechaCaducidad,
    this.proveedor,
    this.precioCompra,
    this.precioVentaMayorista,
    this.precioVentaMinorista,
    this.stockMinimo = 300,
    this.mermas = 0,
    this.vendidos = 0,
    required this.fechaCreacion,
  });

  // Getters útiles
  bool get estaAgotado => cantidadActual <= 0;
  int get cantidadVendida => vendidos; // Ahora viene del backend
  double get porcentajeDisponible =>
      cantidadInicial > 0 ? (cantidadActual / cantidadInicial) * 100 : 0;
  int get diasParaCaducar => fechaCaducidad.difference(DateTime.now()).inDays;
  bool get estaCaducado => DateTime.now().isAfter(fechaCaducidad);
  bool estaPorCaducar(int diasAlerta) =>
      diasParaCaducar <= diasAlerta && diasParaCaducar > 0;
  bool get activo => cantidadActual > 0 && !estaCaducado;
  
  // Para compatibilidad con código existente que usa "origen"
  String get origen => proveedor ?? 'Sin especificar';

  // Convertir desde JSON
  factory LoteModel.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 Parseando LoteModel desde JSON: ${json.toString()}');
      
      final model = LoteModel(
        id: json['id'] as int?,
        codigoLote: json['codigo_lote'] as String?,
        fechaIngreso: DateTime.parse(json['fecha_recepcion'] as String),
        cantidadInicial: _parseIntSafely(json['cantidad_inicial']),
        cantidadActual: _parseIntSafely(json['cantidad_actual']),
        fechaCaducidad: DateTime.parse(json['fecha_caducidad'] as String),
        proveedor: json['proveedor'] as String?,
        precioCompra: _parseDoubleSafely(json['precio_compra']),
        precioVentaMayorista: _parseDoubleSafely(json['precio_venta_mayorista']),
        precioVentaMinorista: _parseDoubleSafely(json['precio_venta_minorista']),
        stockMinimo: _parseIntSafely(json['stock_minimo'], defaultValue: 300),
        mermas: _parseIntSafely(json['mermas'], defaultValue: 0),
        vendidos: _parseIntSafely(json['vendidos'], defaultValue: 0),
        fechaCreacion: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
      
      print('✅ LoteModel parseado exitosamente: ${model.toString()}');
      return model;
    } catch (e, stackTrace) {
      print('❌ Error parseando LoteModel: $e');
      print('❌ JSON recibido: $json');
      print('❌ StackTrace: $stackTrace');
      rethrow;
    }
  }

  // Helpers para parsear números de forma segura
  static int _parseIntSafely(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? defaultValue;
    if (value is double) return value.toInt();
    return defaultValue;
  }

  static double? _parseDoubleSafely(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (codigoLote != null) 'codigo_lote': codigoLote,
      'fecha_recepcion': fechaIngreso.toIso8601String().split('T')[0],
      'cantidad_inicial': cantidadInicial,
      'cantidad_actual': cantidadActual,
      'fecha_caducidad': fechaCaducidad.toIso8601String().split('T')[0],
      'proveedor': proveedor,
      'precio_compra': precioCompra,
      'precio_venta_mayorista': precioVentaMayorista,
      'precio_venta_minorista': precioVentaMinorista,
      'stock_minimo': stockMinimo,
    };
  }

  // Crear copia con modificaciones
  LoteModel copyWith({
    int? id,
    String? codigoLote,
    DateTime? fechaIngreso,
    int? cantidadInicial,
    int? cantidadActual,
    DateTime? fechaCaducidad,
    String? proveedor,
    double? precioCompra,
    double? precioVentaMayorista,
    double? precioVentaMinorista,
    int? stockMinimo,
    int? mermas,
    int? vendidos,
    DateTime? fechaCreacion,
  }) {
    return LoteModel(
      id: id ?? this.id,
      codigoLote: codigoLote ?? this.codigoLote,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      cantidadInicial: cantidadInicial ?? this.cantidadInicial,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      fechaCaducidad: fechaCaducidad ?? this.fechaCaducidad,
      proveedor: proveedor ?? this.proveedor,
      precioCompra: precioCompra ?? this.precioCompra,
      precioVentaMayorista: precioVentaMayorista ?? this.precioVentaMayorista,
      precioVentaMinorista: precioVentaMinorista ?? this.precioVentaMinorista,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      mermas: mermas ?? this.mermas,
      vendidos: vendidos ?? this.vendidos,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return 'LoteModel(id: $id, codigo: $codigoLote, proveedor: $proveedor, actual: $cantidadActual/$cantidadInicial, caducidad: ${fechaCaducidad.toString().split(' ')[0]})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is LoteModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
