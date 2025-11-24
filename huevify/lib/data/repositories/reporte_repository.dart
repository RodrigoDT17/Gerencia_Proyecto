import '../../domain/models/reporte_periodo.dart';
import '../services/api_service.dart';

class ReporteRepository {
  final ApiService _apiService;

  ReporteRepository(this._apiService);

  /// Obtener reporte de ventas por período
  Future<ReportePeriodo> getReportePorPeriodo(String periodo) async {
    try {
      print('📊 Solicitando reporte período: $periodo');

      final response = await _apiService.get(
        '/reportes/ventas-periodo',
        queryParams: {'periodo': periodo},
      );

      if (response.isSuccess) {
        print('✅ Reporte recibido correctamente');
        return ReportePeriodo.fromJson(response.data);
      } else {
        throw Exception(response.error ?? 'Error al obtener reporte');
      }
    } catch (e) {
      print('❌ Error al obtener reporte: $e');
      rethrow;
    }
  }
}
