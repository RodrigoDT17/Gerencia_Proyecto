/// Entidad de dominio para Configuración
/// Representa los parámetros configurables del sistema
class ConfiguracionEntity {
  final int? id;
  final String nombreEmpresa;
  final int stockMinimo;
  final int diasAlertaCaducidad;
  final double precioMayorista;
  final double precioMinorista;
  final bool notificacionesEmail;
  final String? emailNotificaciones;
  final DateTime fechaActualizacion;

  const ConfiguracionEntity({
    this.id,
    required this.nombreEmpresa,
    required this.stockMinimo,
    required this.diasAlertaCaducidad,
    required this.precioMayorista,
    required this.precioMinorista,
    this.notificacionesEmail = false,
    this.emailNotificaciones,
    required this.fechaActualizacion,
  });

  /// Verifica si las notificaciones por email están activas
  bool get tieneNotificacionesActivas =>
      notificacionesEmail && emailNotificaciones != null;

  /// Verifica si tiene email configurado
  bool get tieneEmailConfigurado =>
      emailNotificaciones != null && emailNotificaciones!.isNotEmpty;

  /// Diferencia de precio entre mayorista y minorista
  double get diferenciaPrecios => precioMinorista - precioMayorista;

  /// Porcentaje de margen entre mayorista y minorista
  double get porcentajeMargen {
    if (precioMayorista == 0) return 0;
    return ((precioMinorista - precioMayorista) / precioMayorista) * 100;
  }

  /// Verifica si el stock mínimo es realista (mayor a 0 y menor a 1000)
  bool get esStockMinimoValido => stockMinimo > 0 && stockMinimo < 1000;

  /// Verifica si los días de alerta son válidos (1-30 días)
  bool get esDiasAlertaValido =>
      diasAlertaCaducidad >= 1 && diasAlertaCaducidad <= 30;

  /// Verifica si los precios son coherentes (minorista >= mayorista)
  bool get sonPreciosCoherentes => precioMinorista >= precioMayorista;

  /// Validación general de la configuración
  bool get esConfiguracionValida {
    return esStockMinimoValido &&
        esDiasAlertaValido &&
        sonPreciosCoherentes &&
        nombreEmpresa.isNotEmpty;
  }

  /// Obtiene un resumen de alertas configuradas
  String get resumenAlertas {
    return 'Alerta de stock: $stockMinimo huevos | '
        'Alerta de caducidad: $diasAlertaCaducidad días';
  }

  /// Obtiene un resumen de precios
  String get resumenPrecios {
    return 'Mayorista: S/ ${precioMayorista.toStringAsFixed(2)} | '
        'Minorista: S/ ${precioMinorista.toStringAsFixed(2)}';
  }

  /// Calcula el precio para una venta según el tipo
  double getPrecioParaTipo(String tipoVenta) {
    return tipoVenta == 'mayorista' ? precioMayorista : precioMinorista;
  }

  /// Verifica si cierto stock está por debajo del mínimo
  bool esBajoStockMinimo(int stockActual) {
    return stockActual < stockMinimo;
  }

  /// Verifica si un lote está próximo a caducar
  bool esProximoCaducar(DateTime fechaCaducidad) {
    final hoy = DateTime.now();
    final dias = fechaCaducidad.difference(hoy).inDays;
    return dias >= 0 && dias <= diasAlertaCaducidad;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfiguracionEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ConfiguracionEntity(empresa: $nombreEmpresa, stockMin: $stockMinimo, diasAlerta: $diasAlertaCaducidad)';
  }

  ConfiguracionEntity copyWith({
    int? id,
    String? nombreEmpresa,
    int? stockMinimo,
    int? diasAlertaCaducidad,
    double? precioMayorista,
    double? precioMinorista,
    bool? notificacionesEmail,
    String? emailNotificaciones,
    DateTime? fechaActualizacion,
  }) {
    return ConfiguracionEntity(
      id: id ?? this.id,
      nombreEmpresa: nombreEmpresa ?? this.nombreEmpresa,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      diasAlertaCaducidad: diasAlertaCaducidad ?? this.diasAlertaCaducidad,
      precioMayorista: precioMayorista ?? this.precioMayorista,
      precioMinorista: precioMinorista ?? this.precioMinorista,
      notificacionesEmail: notificacionesEmail ?? this.notificacionesEmail,
      emailNotificaciones: emailNotificaciones ?? this.emailNotificaciones,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }
}
