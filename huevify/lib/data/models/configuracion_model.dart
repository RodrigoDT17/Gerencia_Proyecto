/// Modelo de datos para Configuración del Sistema
/// Representa los parámetros configurables de la aplicación
class ConfiguracionModel {
  final int? id;
  final String nombreEmpresa;
  final int stockMinimo; // Umbral para alertas de stock bajo
  final int diasAlertaCaducidad; // Días antes de caducidad para alertar
  final DateTime fechaActualizacion;

  ConfiguracionModel({
    this.id,
    required this.nombreEmpresa,
    required this.stockMinimo,
    required this.diasAlertaCaducidad,
    required this.fechaActualizacion,
  });

  // Validaciones
  bool get esStockMinimoValido => stockMinimo > 0;
  bool get esDiasAlertaValido =>
      diasAlertaCaducidad > 0 && diasAlertaCaducidad <= 30;

  // Valores por defecto
  static ConfiguracionModel defaults() {
    return ConfiguracionModel(
      nombreEmpresa: 'Mi Empresa',
      stockMinimo: 100, // 100 huevos mínimo
      diasAlertaCaducidad: 7, // Alertar 7 días antes
      fechaActualizacion: DateTime.now(),
    );
  }

  // Convertir desde JSON
  factory ConfiguracionModel.fromJson(Map<String, dynamic> json) {
    return ConfiguracionModel(
      id: json['id'] as int?,
      nombreEmpresa: json['nombreEmpresa'] as String,
      stockMinimo: json['stockMinimo'] as int,
      diasAlertaCaducidad: json['diasAlertaCaducidad'] as int,
      fechaActualizacion: DateTime.parse(json['fechaActualizacion'] as String),
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombreEmpresa': nombreEmpresa,
      'stockMinimo': stockMinimo,
      'diasAlertaCaducidad': diasAlertaCaducidad,
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  // Crear copia con modificaciones
  ConfiguracionModel copyWith({
    int? id,
    String? nombreEmpresa,
    int? stockMinimo,
    int? diasAlertaCaducidad,
    DateTime? fechaActualizacion,
  }) {
    return ConfiguracionModel(
      id: id ?? this.id,
      nombreEmpresa: nombreEmpresa ?? this.nombreEmpresa,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      diasAlertaCaducidad: diasAlertaCaducidad ?? this.diasAlertaCaducidad,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return 'ConfiguracionModel(empresa: $nombreEmpresa, stockMin: $stockMinimo, diasAlerta: $diasAlertaCaducidad)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ConfiguracionModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
