/// Modelo de datos para Venta
/// Representa una transacción de venta de huevos
class VentaModel {
  final int? id;
  final int loteId; // Referencia al lote vendido
  final int usuarioId; // Vendedor que registró la venta
  final int cantidad; // Cantidad vendida
  final String tipoVenta; // "mayorista" o "minorista"
  final double precioUnitario;
  final double precioTotal;
  final String? cliente; // Nombre del cliente (opcional)
  final DateTime fechaVenta;
  final bool anulada; // Para anular ventas (solo admin)
  final double? costoUnitario;
  final DateTime fechaCreacion;

  VentaModel({
    this.id,
    required this.loteId,
    required this.usuarioId,
    required this.cantidad,
    required this.tipoVenta,
    required this.precioUnitario,
    required this.precioTotal,
    this.costoUnitario,
    this.cliente,
    required this.fechaVenta,
    this.anulada = false,
    required this.fechaCreacion,
  });

  // Getters útiles
  bool get esMayorista => tipoVenta.toLowerCase() == 'mayorista';
  bool get esMinorista => tipoVenta.toLowerCase() == 'minorista';
  bool get esValida => !anulada;

  // Validar tipo de venta
  static bool esTipoVentaValido(String tipo) {
    return ['mayorista', 'minorista'].contains(tipo.toLowerCase());
  }

  // Calcular precio total
  static double calcularPrecioTotal(int cantidad, double precioUnitario) {
    return cantidad * precioUnitario;
  }

  // Convertir desde JSON
  factory VentaModel.fromJson(Map<String, dynamic> json) {
    // Parsear fecha de forma robusta
    DateTime parseFecha(dynamic fechaValue) {
      if (fechaValue == null) return DateTime.now();
      if (fechaValue is String) {
        try {
          return DateTime.parse(fechaValue);
        } catch (e) {
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    // Parsear número de forma segura
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return VentaModel(
      id: parseInt(json['id']),
      loteId: parseInt(json['lote_id']),
      usuarioId: parseInt(json['usuario_id']),
      cantidad: parseInt(json['cantidad_jabas']),
      tipoVenta: (json['tipo_venta'] ?? 'minorista').toString(),
      precioUnitario: parseDouble(json['precio_unitario']),
      precioTotal: parseDouble(json['precio_total']),
      costoUnitario: json['costo_unitario'] != null
          ? parseDouble(json['costo_unitario'])
          : null,
      cliente: json['cliente']?.toString(),
      fechaVenta: parseFecha(json['fecha']),
      anulada: false,
      fechaCreacion: parseFecha(json['fecha']),
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lote_id': loteId,
      'usuario_id': usuarioId,
      'cantidad_jabas': cantidad,
      'tipo_venta': tipoVenta,
      'precio_unitario': precioUnitario,
      'precio_total': precioTotal,
      'costo_unitario': costoUnitario,
      'cliente': cliente,
      'fecha': fechaVenta.toIso8601String(),
    };
  }

  // Crear copia con modificaciones
  VentaModel copyWith({
    int? id,
    int? loteId,
    int? usuarioId,
    int? cantidad,
    String? tipoVenta,
    double? precioUnitario,
    double? precioTotal,
    double? costoUnitario,
    String? cliente,
    DateTime? fechaVenta,
    bool? anulada,
    DateTime? fechaCreacion,
  }) {
    return VentaModel(
      id: id ?? this.id,
      loteId: loteId ?? this.loteId,
      usuarioId: usuarioId ?? this.usuarioId,
      cantidad: cantidad ?? this.cantidad,
      tipoVenta: tipoVenta ?? this.tipoVenta,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      precioTotal: precioTotal ?? this.precioTotal,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      cliente: cliente ?? this.cliente,
      fechaVenta: fechaVenta ?? this.fechaVenta,
      anulada: anulada ?? this.anulada,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return 'VentaModel(id: $id, cantidad: $cantidad, tipo: $tipoVenta, total: S/. $precioTotal, anulada: $anulada)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VentaModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
