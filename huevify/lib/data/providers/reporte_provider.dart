import 'package:flutter/foundation.dart';
import '../../domain/models/reporte_periodo.dart';
import '../repositories/reporte_repository.dart';

class ReporteProvider with ChangeNotifier {
  final ReporteRepository _reporteRepository;

  ReporteProvider(this._reporteRepository);

  // Estado
  ReportePeriodo? _reporteActual;
  bool _isLoading = false;
  String? _error;
  String _periodoSeleccionado = 'hoy'; // 'hoy', 'semana', 'mes'

  // Getters
  ReportePeriodo? get reporteActual => _reporteActual;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get periodoSeleccionado => _periodoSeleccionado;

  /// Cargar reporte por período
  Future<void> cargarReporte({String? periodo}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final periodoAUsar = periodo ?? _periodoSeleccionado;
      print('📊 Cargando reporte para período: $periodoAUsar');

      _reporteActual = await _reporteRepository.getReportePorPeriodo(
        periodoAUsar,
      );
      _periodoSeleccionado = periodoAUsar;

      print('✅ Reporte cargado exitosamente');
      print(
        '   Total ingresos: ${_reporteActual?.estadisticasActuales.totalIngresos}',
      );
      print(
        '   Total ventas: ${_reporteActual?.estadisticasActuales.totalVentas}',
      );
      print('   Ventas diarias: ${_reporteActual?.ventasDiarias.length} días');
    } catch (e) {
      _error = e.toString();
      print('❌ Error al cargar reporte: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cambiar período y recargar
  Future<void> cambiarPeriodo(String nuevoPeriodo) async {
    if (_periodoSeleccionado != nuevoPeriodo) {
      await cargarReporte(periodo: nuevoPeriodo);
    }
  }

  /// Limpiar datos
  void clear() {
    _reporteActual = null;
    _isLoading = false;
    _error = null;
    _periodoSeleccionado = 'hoy';
    notifyListeners();
  }
}
