/// Entidad de dominio para Lote
/// Representa un lote de huevos con su inventario y trazabilidad
class LoteEntity {
  final int? id;
  final DateTime fechaIngreso;
  final int cantidadInicial;
  final int cantidadActual;
  final DateTime fechaCaducidad;
  final String origen; // 'Costa', 'Sierra', 'Selva'
  final String? proveedor;
  final String? loteProveedor;
  final double? precioCompra;
  final int mermas;
  final bool activo;
  final DateTime fechaCreacion;

  const LoteEntity({
    this.id,
    required this.fechaIngreso,
    required this.cantidadInicial,
    required this.cantidadActual,
    required this.fechaCaducidad,
    required this.origen,
    this.proveedor,
    this.loteProveedor,
    this.precioCompra,
    this.mermas = 0,
    this.activo = true,
    required this.fechaCreacion,
  });

  /// Stock disponible para venta (sin contar mermas)
  int get stockDisponible => cantidadActual;

  /// Porcentaje de stock vendido/consumido
  double get porcentajeConsumido {
    if (cantidadInicial == 0) return 0;
    return ((cantidadInicial - cantidadActual) / cantidadInicial) * 100;
  }

  /// Porcentaje de mermas
  double get porcentajeMermas {
    if (cantidadInicial == 0) return 0;
    return (mermas / cantidadInicial) * 100;
  }

  /// Días restantes hasta la caducidad
  int get diasHastaCaducidad {
    final hoy = DateTime.now();
    return fechaCaducidad.difference(hoy).inDays;
  }

  /// Verifica si el lote está caducado
  bool get estaCaducado => diasHastaCaducidad < 0;

  /// Verifica si el lote está próximo a caducar (menos de 7 días)
  bool get proximoCaducar => diasHastaCaducidad >= 0 && diasHastaCaducidad <= 7;

  /// Verifica si el lote tiene stock disponible
  bool get tieneStock => cantidadActual > 0;

  /// Verifica si el lote está activo y tiene stock
  bool get disponibleVenta => activo && tieneStock && !estaCaducado;

  /// Prioridad FIFO (menor = más prioritario)
  /// Combina antiguedad y proximidad a caducidad
  double get prioridadFifo {
    final diasDesdeIngreso = DateTime.now().difference(fechaIngreso).inDays;
    final factorCaducidad = estaCaducado ? 1000 : (100 - diasHastaCaducidad);
    return (diasDesdeIngreso * 0.3) + (factorCaducidad * 0.7);
  }

  /// Verifica si se puede descontar cierta cantidad
  bool puedeDescontar(int cantidad) {
    return stockDisponible >= cantidad;
  }

  /// Calcula el valor total del lote (si tiene precio)
  double? get valorTotal {
    if (precioCompra == null) return null;
    return cantidadActual * precioCompra!;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoteEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'LoteEntity(id: $id, origen: $origen, stock: $cantidadActual, caducidad: $fechaCaducidad)';
  }

  LoteEntity copyWith({
    int? id,
    DateTime? fechaIngreso,
    int? cantidadInicial,
    int? cantidadActual,
    DateTime? fechaCaducidad,
    String? origen,
    String? proveedor,
    String? loteProveedor,
    double? precioCompra,
    int? mermas,
    bool? activo,
    DateTime? fechaCreacion,
  }) {
    return LoteEntity(
      id: id ?? this.id,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      cantidadInicial: cantidadInicial ?? this.cantidadInicial,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      fechaCaducidad: fechaCaducidad ?? this.fechaCaducidad,
      origen: origen ?? this.origen,
      proveedor: proveedor ?? this.proveedor,
      loteProveedor: loteProveedor ?? this.loteProveedor,
      precioCompra: precioCompra ?? this.precioCompra,
      mermas: mermas ?? this.mermas,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}
