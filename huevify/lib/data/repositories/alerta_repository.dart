import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/constants.dart';

/// Repositorio para operaciones con alertas
class AlertaRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  AlertaRepository({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // ========== LISTAR ALERTAS ==========

  /// Obtiene todas las alertas
  Future<List<AlertaModel>> getAllAlertas() async {
    try {
      final response = await _apiService.get(ApiConstants.alertas);

      if (response.isSuccess) {
        final alertasJson = response.data as List;
        final alertas = alertasJson
            .map((json) => AlertaModel.fromJson(json))
            .toList();

        // Guardar en cache
        await _storageService.cacheAlertas(
          alertasJson.cast<Map<String, dynamic>>(),
        );

        return alertas;
      } else {
        return _getAlertasFromCache();
      }
    } catch (e) {
      return _getAlertasFromCache();
    }
  }

  /// Obtiene solo alertas pendientes (no atendidas)
  Future<List<AlertaModel>> getAlertasPendientes() async {
    try {
      print('🔔 Solicitando alertas pendientes...');
      final response = await _apiService.get(ApiConstants.alertasPendientes);

      print('🔔 Respuesta recibida - Success: ${response.isSuccess}');

      if (response.isSuccess) {
        final data = response.data;
        print('🔔 Tipo de data: ${data.runtimeType}');
        print('🔔 Data completa: $data');

        // El backend devuelve {alertas: [], total: X}
        final alertasData = data is Map ? data['alertas'] : data;

        if (alertasData is List) {
          print('🔔 Alertas encontradas: ${alertasData.length}');
          if (alertasData.isNotEmpty) {
            print('🔔 Primera alerta: ${alertasData[0]}');
          }

          final alertas = alertasData
              .map((json) {
                try {
                  return AlertaModel.fromJson(json);
                } catch (e) {
                  print('❌ Error parseando alerta: $e');
                  print('   JSON problemático: $json');
                  return null;
                }
              })
              .whereType<AlertaModel>()
              .toList();

          print('✅ Alertas parseadas correctamente: ${alertas.length}');
          return alertas;
        } else {
          print('⚠️ alertasData no es una lista: ${alertasData.runtimeType}');
          return [];
        }
      } else {
        print('❌ Response no exitosa: ${response.error}');
        // Filtrar pendientes del cache
        final allAlertas = await _getAlertasFromCache();
        return allAlertas.where((alerta) => !alerta.atendida).toList();
      }
    } catch (e, stackTrace) {
      print('❌ Error en getAlertasPendientes: $e');
      print('   StackTrace: $stackTrace');
      final allAlertas = await _getAlertasFromCache();
      return allAlertas.where((alerta) => !alerta.atendida).toList();
    }
  }

  /// Obtiene alerta por ID
  Future<AlertaModel?> getAlertaById(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.alertaById(id));

      if (response.isSuccess) {
        return AlertaModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== MARCAR ALERTA COMO ATENDIDA ==========

  /// Marca una alerta como atendida
  Future<bool> marcarAtendida(int id) async {
    try {
      print('📝 Marcando alerta $id como atendida...');
      final response = await _apiService.put(
        ApiConstants.marcarAtendida(id),
        body: {},
      );

      print('✅ Respuesta marcar atendida: ${response.isSuccess}');

      return response.isSuccess;
    } catch (e, stackTrace) {
      print('❌ Error al marcar alerta como atendida: $e');
      print('   StackTrace: $stackTrace');
      return false;
    }
  }

  // ========== GENERAR ALERTAS ==========

  /// Solicita al backend generar alertas automáticas
  /// (caducidad y stock mínimo)
  Future<List<AlertaModel>> generarAlertas() async {
    try {
      final response = await _apiService.post(ApiConstants.generarAlertas);

      if (response.isSuccess) {
        final alertasJson = response.data as List;
        return alertasJson.map((json) => AlertaModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // ========== CONTAR ALERTAS ==========

  /// Cuenta alertas pendientes
  Future<int> contarAlertasPendientes() async {
    try {
      final alertas = await getAlertasPendientes();
      return alertas.length;
    } catch (e) {
      return 0;
    }
  }

  /// Cuenta alertas por prioridad
  Future<Map<String, int>> contarAlertasPorPrioridad() async {
    try {
      final alertas = await getAlertasPendientes();

      int alta = 0;
      int media = 0;
      int baja = 0;

      for (var alerta in alertas) {
        if (alerta.esPrioridadAlta) {
          alta++;
        } else if (alerta.esPrioridadMedia) {
          media++;
        } else {
          baja++;
        }
      }

      return {'alta': alta, 'media': media, 'baja': baja};
    } catch (e) {
      return {'alta': 0, 'media': 0, 'baja': 0};
    }
  }

  /// Cuenta alertas por tipo
  Future<Map<String, int>> contarAlertasPorTipo() async {
    try {
      final alertas = await getAlertasPendientes();

      int caducidad = 0;
      int stockMinimo = 0;

      for (var alerta in alertas) {
        if (alerta.esCaducidad) {
          caducidad++;
        } else if (alerta.esStockMinimo) {
          stockMinimo++;
        }
      }

      return {'caducidad': caducidad, 'stock_minimo': stockMinimo};
    } catch (e) {
      return {'caducidad': 0, 'stock_minimo': 0};
    }
  }

  // ========== MÉTODOS DE CACHE ==========

  /// Obtiene alertas desde el cache local
  List<AlertaModel> _getAlertasFromCache() {
    final cachedAlertas = _storageService.getCachedAlertas();
    if (cachedAlertas == null) return [];

    try {
      return cachedAlertas.map((json) => AlertaModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Limpia el cache de alertas
  Future<void> clearCache() async {
    await _storageService.remove('cache_alertas');
  }
}
