class EstadisticasPeriodo {
  final int totalVentas;
  final int totalJabas;
  final double totalIngresos;
  final double totalGanancia;
  final double precioPromedio;

  EstadisticasPeriodo({
    required this.totalVentas,
    required this.totalJabas,
    required this.totalIngresos,
    required this.totalGanancia,
    required this.precioPromedio,
  });

  factory EstadisticasPeriodo.fromJson(Map<String, dynamic> json) {
    return EstadisticasPeriodo(
      totalVentas: json['total_ventas'] ?? 0,
      totalJabas: json['total_jabas'] ?? 0,
      totalIngresos: (json['total_ingresos'] ?? 0).toDouble(),
      totalGanancia: (json['total_ganancia'] ?? 0).toDouble(),
      precioPromedio: (json['precio_promedio'] ?? 0).toDouble(),
    );
  }
}

class Comparacion {
  final double cambioVentas;
  final double cambioJabas;
  final double cambioIngresos;
  final double cambioGanancia;

  Comparacion({
    required this.cambioVentas,
    required this.cambioJabas,
    required this.cambioIngresos,
    required this.cambioGanancia,
  });

  factory Comparacion.fromJson(Map<String, dynamic> json) {
    return Comparacion(
      cambioVentas: (json['cambio_ventas'] ?? 0).toDouble(),
      cambioJabas: (json['cambio_jabas'] ?? 0).toDouble(),
      cambioIngresos: (json['cambio_ingresos'] ?? 0).toDouble(),
      cambioGanancia: (json['cambio_ganancia'] ?? 0).toDouble(),
    );
  }
}

class VentaDiaria {
  final String fecha;
  final int numVentas;
  final int totalJabas;
  final double totalIngresos;
  final double totalGanancia;

  VentaDiaria({
    required this.fecha,
    required this.numVentas,
    required this.totalJabas,
    required this.totalIngresos,
    required this.totalGanancia,
  });

  factory VentaDiaria.fromJson(Map<String, dynamic> json) {
    return VentaDiaria(
      fecha: json['fecha'] ?? '',
      numVentas: json['num_ventas'] ?? 0,
      totalJabas: json['total_jabas'] ?? 0,
      totalIngresos: (json['total_ingresos'] ?? 0).toDouble(),
      totalGanancia: (json['total_ganancia'] ?? 0).toDouble(),
    );
  }
}

class ReportePeriodo {
  final String periodo;
  final String fechaInicio;
  final String fechaFin;
  final EstadisticasPeriodo estadisticasActuales;
  final EstadisticasPeriodo estadisticasPrevias;
  final Comparacion comparacion;
  final List<VentaDiaria> ventasDiarias;

  ReportePeriodo({
    required this.periodo,
    required this.fechaInicio,
    required this.fechaFin,
    required this.estadisticasActuales,
    required this.estadisticasPrevias,
    required this.comparacion,
    required this.ventasDiarias,
  });

  factory ReportePeriodo.fromJson(Map<String, dynamic> json) {
    return ReportePeriodo(
      periodo: json['periodo'] ?? 'hoy',
      fechaInicio: json['fecha_inicio'] ?? '',
      fechaFin: json['fecha_fin'] ?? '',
      estadisticasActuales: EstadisticasPeriodo.fromJson(
        json['estadisticas_actuales'] ?? {},
      ),
      estadisticasPrevias: EstadisticasPeriodo.fromJson(
        json['estadisticas_previas'] ?? {},
      ),
      comparacion: Comparacion.fromJson(json['comparacion'] ?? {}),
      ventasDiarias:
          (json['ventas_diarias'] as List<dynamic>?)
              ?.map((v) => VentaDiaria.fromJson(v))
              .toList() ??
          [],
    );
  }
}
