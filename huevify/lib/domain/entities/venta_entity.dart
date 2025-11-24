/// Entidad de dominio para Venta
/// Representa una transacción de venta de huevos
class VentaEntity {
  final int? id;
  final int loteId;
  final int usuarioId;
  final int cantidad;
  final String tipoVenta; // 'mayorista' o 'minorista'
  final double precioUnitario;
  final double precioTotal;
  final String? cliente;
  final String? observaciones;
  final DateTime fechaVenta;
  final bool anulada;
  final String? motivoAnulacion;
  final DateTime? fechaAnulacion;
  final double? costoUnitario;
  final DateTime fechaCreacion;

  const VentaEntity({
    this.id,
    required this.loteId,
    required this.usuarioId,
    required this.cantidad,
    required this.tipoVenta,
    required this.precioUnitario,
    required this.precioTotal,
    this.costoUnitario,
    this.cliente,
    this.observaciones,
    required this.fechaVenta,
    this.anulada = false,
    this.motivoAnulacion,
    this.fechaAnulacion,
    required this.fechaCreacion,
  });

  /// Verifica si es venta mayorista
  bool get isMayorista => tipoVenta == 'mayorista';

  /// Verifica si es venta minorista
  bool get isMinorista => tipoVenta == 'minorista';

  /// Verifica si la venta está activa (no anulada)
  bool get isActiva => !anulada;

  /// Verifica si la venta puede ser anulada
  /// Criterio: No debe estar ya anulada y debe ser del mismo día
  bool get puedeAnularse {
    if (anulada) return false;
    final hoy = DateTime.now();
    return fechaVenta.year == hoy.year &&
        fechaVenta.month == hoy.month &&
        fechaVenta.day == hoy.day;
  }

  /// Calcula el precio unitario efectivo (considerando si está anulada)
  double get precioUnitarioEfectivo => anulada ? 0 : precioUnitario;

  /// Calcula el total efectivo (considerando si está anulada)
  double get totalEfectivo => anulada ? 0 : precioTotal;

  /// Calcula la ganancia total de la venta
  /// Retorna null si no se tiene el costo unitario
  double? get ganancia {
    if (costoUnitario == null || anulada) return null;
    return (precioUnitario - costoUnitario!) * cantidad;
  }

  /// Validación de coherencia del precio total
  bool get esPrecioCoherente {
    final calculado = cantidad * precioUnitario;
    final diferencia = (precioTotal - calculado).abs();
    return diferencia < 0.01; // Tolerancia de 1 centavo por redondeo
  }

  /// Obtiene un resumen de la venta
  String get resumen {
    final tipo = isMayorista ? 'Mayorista' : 'Minorista';
    final estado = anulada ? '(ANULADA)' : '';
    return '$tipo - $cantidad huevos - S/ ${precioTotal.toStringAsFixed(2)} $estado';
  }

  /// Verifica si la venta tiene cliente asignado
  bool get tieneCliente => cliente != null && cliente!.isNotEmpty;

  /// Cantidad de jabas vendidas (asumiendo 30 huevos por jaba)
  double get jabasVendidas => cantidad / 30;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VentaEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'VentaEntity(id: $id, cantidad: $cantidad, tipo: $tipoVenta, total: S/ $precioTotal)';
  }

  VentaEntity copyWith({
    int? id,
    int? loteId,
    int? usuarioId,
    int? cantidad,
    String? tipoVenta,
    double? precioUnitario,
    double? precioTotal,
    String? cliente,
    String? observaciones,
    DateTime? fechaVenta,
    bool? anulada,
    String? motivoAnulacion,
    DateTime? fechaAnulacion,
    double? costoUnitario,
    DateTime? fechaCreacion,
  }) {
    return VentaEntity(
      id: id ?? this.id,
      loteId: loteId ?? this.loteId,
      usuarioId: usuarioId ?? this.usuarioId,
      cantidad: cantidad ?? this.cantidad,
      tipoVenta: tipoVenta ?? this.tipoVenta,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      precioTotal: precioTotal ?? this.precioTotal,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      cliente: cliente ?? this.cliente,
      observaciones: observaciones ?? this.observaciones,
      fechaVenta: fechaVenta ?? this.fechaVenta,
      anulada: anulada ?? this.anulada,
      motivoAnulacion: motivoAnulacion ?? this.motivoAnulacion,
      fechaAnulacion: fechaAnulacion ?? this.fechaAnulacion,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}
