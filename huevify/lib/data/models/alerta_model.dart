/// Modelo de datos para Alerta
/// Representa notificaciones del sistema sobre caducidad o stock bajo
class AlertaModel {
  final int? id;
  final String tipo; // "caducidad", "stock_minimo"
  final int? loteId; // null si es alerta de stock general
  final String mensaje;
  final String prioridad; // "baja", "media", "alta"
  final bool atendida;
  final DateTime fechaCreacion;
  final DateTime? fechaAtendida;

  AlertaModel({
    this.id,
    required this.tipo,
    this.loteId,
    required this.mensaje,
    required this.prioridad,
    this.atendida = false,
    required this.fechaCreacion,
    this.fechaAtendida,
  });

  // Getters útiles
  bool get esCaducidad => tipo.toLowerCase() == 'caducidad';
  bool get esStockMinimo => tipo.toLowerCase() == 'stock_minimo';
  bool get esPrioridadAlta => prioridad.toLowerCase() == 'alta';
  bool get esPrioridadMedia => prioridad.toLowerCase() == 'media';
  bool get esPrioridadBaja => prioridad.toLowerCase() == 'baja';
  bool get estaPendiente => !atendida;

  // Validar tipo de alerta
  static bool esTipoValido(String tipo) {
    return ['caducidad', 'stock_minimo'].contains(tipo.toLowerCase());
  }

  // Validar prioridad
  static bool esPrioridadValida(String prioridad) {
    return ['baja', 'media', 'alta'].contains(prioridad.toLowerCase());
  }

  // Determinar prioridad automáticamente según días para caducidad
  static String calcularPrioridad(int diasRestantes) {
    if (diasRestantes <= 2) return 'alta';
    if (diasRestantes <= 5) return 'media';
    return 'baja';
  }

  // Convertir desde JSON
  factory AlertaModel.fromJson(Map<String, dynamic> json) {
    // Helper para parsear booleano (MySQL devuelve 0/1)
    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is int) return value != 0;
      if (value is String) return value.toLowerCase() == 'true' || value == '1';
      return false;
    }

    return AlertaModel(
      id: json['id'] as int?,
      tipo: json['tipo'] as String,
      loteId: json['lote_id'] as int?,
      mensaje: json['mensaje'] as String,
      prioridad: json['prioridad'] as String,
      atendida: parseBool(json['atendida']),
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaAtendida: json['fecha_atendida'] != null
          ? DateTime.parse(json['fecha_atendida'] as String)
          : null,
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipo': tipo,
      'lote_id': loteId,
      'mensaje': mensaje,
      'prioridad': prioridad,
      'atendida': atendida,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_atendida': fechaAtendida?.toIso8601String(),
    };
  }

  // Crear copia con modificaciones
  AlertaModel copyWith({
    int? id,
    String? tipo,
    int? loteId,
    String? mensaje,
    String? prioridad,
    bool? atendida,
    DateTime? fechaCreacion,
    DateTime? fechaAtendida,
  }) {
    return AlertaModel(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      loteId: loteId ?? this.loteId,
      mensaje: mensaje ?? this.mensaje,
      prioridad: prioridad ?? this.prioridad,
      atendida: atendida ?? this.atendida,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaAtendida: fechaAtendida ?? this.fechaAtendida,
    );
  }

  @override
  String toString() {
    return 'AlertaModel(id: $id, tipo: $tipo, prioridad: $prioridad, atendida: $atendida)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AlertaModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
