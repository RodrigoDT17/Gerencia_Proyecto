/// Entidad de dominio para Alerta
/// Representa una alerta del sistema (caducidad o stock bajo)
class AlertaEntity {
  final int? id;
  final String tipo; // 'caducidad' o 'stock_minimo'
  final String prioridad; // 'alta', 'media', 'baja'
  final String mensaje;
  final int? loteId;
  final bool atendida;
  final DateTime? fechaAtendida;
  final DateTime fechaCreacion;

  const AlertaEntity({
    this.id,
    required this.tipo,
    required this.prioridad,
    required this.mensaje,
    this.loteId,
    this.atendida = false,
    this.fechaAtendida,
    required this.fechaCreacion,
  });

  /// Verifica si es alerta de caducidad
  bool get isCaducidad => tipo == 'caducidad';

  /// Verifica si es alerta de stock mínimo
  bool get isStockMinimo => tipo == 'stock_minimo';

  /// Verifica si la alerta es de prioridad alta
  bool get isAlta => prioridad == 'alta';

  /// Verifica si la alerta es de prioridad media
  bool get isMedia => prioridad == 'media';

  /// Verifica si la alerta es de prioridad baja
  bool get isBaja => prioridad == 'baja';

  /// Verifica si la alerta está pendiente
  bool get isPendiente => !atendida;

  /// Verifica si la alerta tiene lote asociado
  bool get tieneLote => loteId != null;

  /// Días desde que se creó la alerta
  int get diasDesdeCreacion {
    final hoy = DateTime.now();
    return hoy.difference(fechaCreacion).inDays;
  }

  /// Verifica si la alerta es antigua (más de 7 días sin atender)
  bool get esAntigua => isPendiente && diasDesdeCreacion > 7;

  /// Obtiene el nivel de urgencia numérico (para ordenamiento)
  /// 1 = alta, 2 = media, 3 = baja
  int get nivelUrgencia {
    switch (prioridad) {
      case 'alta':
        return 1;
      case 'media':
        return 2;
      case 'baja':
        return 3;
      default:
        return 4;
    }
  }

  /// Obtiene un ícono representativo según el tipo
  String get icono {
    if (isCaducidad) return '⏰';
    if (isStockMinimo) return '📦';
    return '⚠️';
  }

  /// Obtiene un color representativo según la prioridad
  /// (Esto se puede usar con AppColors en la UI)
  String get colorPrioridad {
    switch (prioridad) {
      case 'alta':
        return 'red';
      case 'media':
        return 'orange';
      case 'baja':
        return 'yellow';
      default:
        return 'grey';
    }
  }

  /// Resumen legible de la alerta
  String get resumen {
    final estado = atendida ? '[ATENDIDA]' : '[PENDIENTE]';
    final tipoTexto = isCaducidad ? 'Caducidad' : 'Stock Bajo';
    return '$estado $tipoTexto - $prioridad - $mensaje';
  }

  /// Verifica si se puede marcar como atendida
  bool get puedeAtenderse => !atendida;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AlertaEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'AlertaEntity(id: $id, tipo: $tipo, prioridad: $prioridad, atendida: $atendida)';
  }

  AlertaEntity copyWith({
    int? id,
    String? tipo,
    String? prioridad,
    String? mensaje,
    int? loteId,
    bool? atendida,
    DateTime? fechaAtendida,
    DateTime? fechaCreacion,
  }) {
    return AlertaEntity(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      prioridad: prioridad ?? this.prioridad,
      mensaje: mensaje ?? this.mensaje,
      loteId: loteId ?? this.loteId,
      atendida: atendida ?? this.atendida,
      fechaAtendida: fechaAtendida ?? this.fechaAtendida,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}
