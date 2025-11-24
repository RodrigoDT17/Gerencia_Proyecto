import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Get Ventas del Día
/// Obtiene todas las ventas realizadas hoy
class GetVentasDiariasUseCase {
  final VentaRepository _ventaRepository;

  GetVentasDiariasUseCase(this._ventaRepository);

  /// Ejecuta la obtención de ventas diarias
  Future<List<VentaEntity>> execute() async {
    try {
      print('🔄 GetVentasDiariasUseCase: Ejecutando...');
      final ventaModels = await _ventaRepository.getVentasDiarias();
      print(
        '✅ GetVentasDiariasUseCase: Modelos obtenidos: ${ventaModels.length}',
      );

      final entities = VentaMapper.toEntityList(ventaModels);
      print('✅ GetVentasDiariasUseCase: Entities mapeadas: ${entities.length}');

      return entities;
    } catch (e, stackTrace) {
      print('❌ GetVentasDiariasUseCase: Error: $e');
      print('❌ StackTrace: $stackTrace');
      return [];
    }
  }
}
