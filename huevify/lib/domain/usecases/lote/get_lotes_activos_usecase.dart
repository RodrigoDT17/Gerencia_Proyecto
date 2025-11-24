import '../../../data/repositories/repositories.dart';
import '../../entities/entities.dart';
import '../../mappers/mappers.dart';

/// Caso de uso: Get Lotes Activos
/// Obtiene todos los lotes activos con stock disponible
class GetLotesActivosUseCase {
  final LoteRepository _loteRepository;

  GetLotesActivosUseCase(this._loteRepository);

  /// Ejecuta la obtención de lotes activos
  /// Retorna lista vacía si hay error
  Future<List<LoteEntity>> execute() async {
    try {
      final loteModels = await _loteRepository.getLotesActivos();
      return LoteMapper.toEntityList(loteModels);
    } catch (e) {
      return [];
    }
  }
}
