import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/constants.dart';

/// Repositorio para operaciones con lotes de inventario
class LoteRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  LoteRepository({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // ========== LISTAR LOTES ==========

  /// Obtiene todos los lotes
  Future<List<LoteModel>> getAllLotes() async {
    try {
      final response = await _apiService.get(ApiConstants.lotes);

      if (response.isSuccess) {
        // El backend devuelve {lotes: [...], total: ...}
        final responseData = response.data as Map<String, dynamic>;
        final lotesJson = responseData['lotes'] as List;

        final lotes = lotesJson
            .map((json) => LoteModel.fromJson(json))
            .toList();

        // Guardar en cache
        await _storageService.cacheLotes(
          lotesJson.cast<Map<String, dynamic>>(),
        );

        return lotes;
      } else {
        // Retornar cache si hay error
        return _getLotesFromCache();
      }
    } catch (e) {
      // Retornar cache en caso de error
      return _getLotesFromCache();
    }
  }

  /// Obtiene solo lotes activos
  Future<List<LoteModel>> getLotesActivos() async {
    try {
      print('🔄 LoteRepository: Solicitando lotes activos...');
      
      // Usar el mismo endpoint /lotes ya que el backend devuelve todos
      final response = await _apiService.get(ApiConstants.lotes);

      print('📡 LoteRepository: Respuesta recibida - Success: ${response.isSuccess}');
      
      if (response.isSuccess) {
        // El backend devuelve {lotes: [...], total: ...}
        final responseData = response.data as Map<String, dynamic>;
        print('📦 LoteRepository: Datos de respuesta: ${responseData.keys}');
        
        final lotesJson = responseData['lotes'] as List;
        print('✅ LoteRepository: ${lotesJson.length} lotes recibidos del backend');
        
        if (lotesJson.isNotEmpty) {
          print('🔍 LoteRepository: Primer lote JSON: ${lotesJson.first}');
        }

        final lotes = lotesJson
            .map((json) {
              try {
                return LoteModel.fromJson(json);
              } catch (e) {
                print('❌ Error parseando lote individual: $e');
                print('❌ JSON problemático: $json');
                return null;
              }
            })
            .whereType<LoteModel>() // Filtra los nulls
            .toList();

        print('✅ LoteRepository: ${lotes.length} lotes parseados correctamente');

        // Filtrar solo los activos en el cliente
        final lotesActivos = lotes.where((lote) => lote.activo && !lote.estaAgotado).toList();
        print('✅ LoteRepository: ${lotesActivos.length} lotes activos después del filtro');
        
        return lotesActivos;
      } else {
        print('⚠️ LoteRepository: Respuesta no exitosa, usando cache');
        // Filtrar activos del cache
        final allLotes = _getLotesFromCache();
        return allLotes
            .where((lote) => lote.activo && !lote.estaAgotado)
            .toList();
      }
    } catch (e, stackTrace) {
      print('❌ LoteRepository: Error en getLotesActivos: $e');
      print('❌ StackTrace: $stackTrace');
      
      final allLotes = _getLotesFromCache();
      return allLotes
          .where((lote) => lote.activo && !lote.estaAgotado)
          .toList();
    }
  }

  /// Obtiene lotes próximos a caducar
  Future<List<LoteModel>> getLotesPorCaducar({int? diasAlerta}) async {
    try {
      final queryParams = diasAlerta != null
          ? {'dias': diasAlerta.toString()}
          : null;
      final response = await _apiService.get(
        ApiConstants.lotesPorCaducar,
        queryParams: queryParams,
      );

      if (response.isSuccess) {
        final lotesJson = response.data as List;
        return lotesJson.map((json) => LoteModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // ========== OBTENER LOTE POR ID ==========

  /// Obtiene un lote específico por ID
  Future<LoteModel?> getLoteById(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.loteById(id));

      if (response.isSuccess) {
        return LoteModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== CREAR LOTE ==========

  /// Crea un nuevo lote
  Future<LoteModel?> createLote(LoteModel lote) async {
    try {
      final response = await _apiService.post(
        ApiConstants.lotes,
        body: lote.toJson(),
      );

      if (response.isSuccess) {
        return LoteModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== ACTUALIZAR LOTE ==========

  /// Actualiza un lote existente
  Future<LoteModel?> updateLote(int id, LoteModel lote) async {
    try {
      final response = await _apiService.put(
        ApiConstants.loteById(id),
        body: lote.toJson(),
      );

      if (response.isSuccess) {
        return LoteModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== ELIMINAR LOTE ==========

  /// Elimina un lote (solo administrador)
  Future<bool> deleteLote(int id) async {
    try {
      final response = await _apiService.delete(ApiConstants.loteById(id));
      return response.isSuccess;
    } catch (e) {
      return false;
    }
  }

  // ========== REGISTRAR MERMA ==========

  /// Registra merma/pérdida en un lote
  Future<LoteModel?> registrarMerma({
    required int loteId,
    required int cantidad,
    String? motivo,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.registrarMerma(loteId),
        body: {'cantidad': cantidad, 'motivo': motivo},
      );

      if (response.isSuccess) {
        return LoteModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== DESCONTAR STOCK ==========

  /// Descuenta stock de un lote (usado por ventas)
  Future<LoteModel?> descontarStock({
    required int loteId,
    required int cantidad,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.descontarStock(loteId),
        body: {'cantidad': cantidad},
      );

      if (response.isSuccess) {
        return LoteModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== STOCK TOTAL ==========

  /// Calcula el stock total disponible
  Future<int> getStockTotal() async {
    try {
      final lotes = await getLotesActivos();
      return lotes.fold<int>(0, (sum, lote) => sum + lote.cantidadActual);
    } catch (e) {
      return 0;
    }
  }

  // ========== MÉTODOS DE CACHE ==========

  /// Obtiene lotes desde el cache local
  List<LoteModel> _getLotesFromCache() {
    final cachedLotes = _storageService.getCachedLotes();
    if (cachedLotes == null) return [];

    try {
      return cachedLotes.map((json) => LoteModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Limpia el cache de lotes
  Future<void> clearCache() async {
    await _storageService.remove('cache_lotes');
  }
}
