import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/constants.dart';

/// Repositorio para operaciones de ventas
class VentaRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  VentaRepository({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // ========== LISTAR VENTAS ==========

  /// Obtiene todas las ventas
  Future<List<VentaModel>> getAllVentas() async {
    try {
      final response = await _apiService.get(ApiConstants.ventas);

      if (response.isSuccess) {
        final ventasJson = response.data as List;
        final ventas = ventasJson
            .map((json) => VentaModel.fromJson(json))
            .toList();

        // Guardar en cache
        await _storageService.cacheVentas(
          ventasJson.cast<Map<String, dynamic>>(),
        );

        return ventas;
      } else {
        return _getVentasFromCache();
      }
    } catch (e) {
      return _getVentasFromCache();
    }
  }

  /// Obtiene ventas diarias
  Future<List<VentaModel>> getVentasDiarias() async {
    try {
      final response = await _apiService.get(ApiConstants.ventasDiarias);

      print('🔍 Respuesta ventas diarias - Success: ${response.isSuccess}');
      print('🔍 Tipo de data: ${response.data.runtimeType}');

      if (response.isSuccess) {
        // El backend devuelve {fecha, ventas: [...], resumen}
        final responseData = response.data as Map<String, dynamic>;
        print('🔍 Keys en responseData: ${responseData.keys.toList()}');

        final ventasJson = responseData['ventas'] as List;
        print('🔍 Cantidad de ventas en JSON: ${ventasJson.length}');

        if (ventasJson.isNotEmpty) {
          print('🔍 Primera venta JSON: ${ventasJson[0]}');
        }

        final ventas = ventasJson.map((json) {
          try {
            return VentaModel.fromJson(json);
          } catch (e) {
            print('❌ Error parseando venta: $e');
            print('❌ JSON problemático: $json');
            rethrow;
          }
        }).toList();

        // Actualizar cache local: si el servidor devolvió ventas, guardarlas;
        // si devolvió lista vacía, limpiar cache para evitar mostrar ventas obsoletas.
        try {
          if (ventasJson.isNotEmpty) {
            await _storageService.cacheVentas(
              ventasJson.cast<Map<String, dynamic>>(),
            );
            print('💾 Cache de ventas actualizado: ${ventasJson.length} items');
          } else {
            await _storageService.remove('cache_ventas');
            print('🧹 Cache de ventas limpiado (lista vacía del servidor)');
          }
        } catch (e) {
          print('⚠️ Error actualizando cache local de ventas: $e');
        }

        print('✅ Ventas parseadas exitosamente: ${ventas.length}');
        return ventas;
      } else {
        print('⚠️ Respuesta no exitosa');
        return [];
      }
    } catch (e, stackTrace) {
      print('❌ Error en getVentasDiarias: $e');
      print('❌ StackTrace: $stackTrace');
      return [];
    }
  }

  /// Obtiene ventas semanales
  Future<List<VentaModel>> getVentasSemanales() async {
    try {
      final response = await _apiService.get(ApiConstants.ventasSemanales);

      if (response.isSuccess) {
        final ventasJson = response.data as List;
        return ventasJson.map((json) => VentaModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  /// Obtiene ventas por rango de fechas
  Future<List<VentaModel>> getVentasPorFecha({
    required DateTime desde,
    required DateTime hasta,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConstants.ventasPorFecha,
        queryParams: {
          'desde': desde.toIso8601String(),
          'hasta': hasta.toIso8601String(),
        },
      );

      if (response.isSuccess) {
        final ventasJson = response.data as List;
        return ventasJson.map((json) => VentaModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // ========== OBTENER VENTA POR ID ==========

  /// Obtiene una venta específica por ID
  Future<VentaModel?> getVentaById(int id) async {
    try {
      final response = await _apiService.get(ApiConstants.ventaById(id));

      if (response.isSuccess) {
        return VentaModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== REGISTRAR VENTA ==========

  /// Registra una nueva venta
  /// El backend se encarga de aplicar FIFO automáticamente
  Future<VentaModel?> registrarVenta(VentaModel venta) async {
    try {
      final response = await _apiService.post(
        ApiConstants.ventas,
        body: venta.toJson(),
      );

      if (response.isSuccess) {
        return VentaModel.fromJson(response.data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== ANULAR VENTA ==========

  /// Anula una venta existente (solo administrador)
  Future<bool> anularVenta(int id) async {
    try {
      final response = await _apiService.post(ApiConstants.anularVenta(id));

      return response.isSuccess;
    } catch (e) {
      return false;
    }
  }

  // ========== REPORTES ==========

  /// Calcula el total de ventas en un período
  Future<double> getTotalVentas({
    required DateTime desde,
    required DateTime hasta,
  }) async {
    try {
      final ventas = await getVentasPorFecha(desde: desde, hasta: hasta);
      return ventas
          .where((v) => !v.anulada)
          .fold<double>(0.0, (sum, venta) => sum + venta.precioTotal);
    } catch (e) {
      return 0.0;
    }
  }

  /// Obtiene cantidad total vendida en un período
  Future<int> getCantidadVendida({
    required DateTime desde,
    required DateTime hasta,
  }) async {
    try {
      final ventas = await getVentasPorFecha(desde: desde, hasta: hasta);
      return ventas
          .where((v) => !v.anulada)
          .fold<int>(0, (sum, venta) => sum + venta.cantidad);
    } catch (e) {
      return 0;
    }
  }

  /// Obtiene ventas por tipo (mayorista/minorista)
  Future<Map<String, double>> getVentasPorTipo({
    required DateTime desde,
    required DateTime hasta,
  }) async {
    try {
      final ventas = await getVentasPorFecha(desde: desde, hasta: hasta);

      double totalMayorista = 0.0;
      double totalMinorista = 0.0;

      for (var venta in ventas) {
        if (!venta.anulada) {
          if (venta.esMayorista) {
            totalMayorista += venta.precioTotal;
          } else {
            totalMinorista += venta.precioTotal;
          }
        }
      }

      return {'mayorista': totalMayorista, 'minorista': totalMinorista};
    } catch (e) {
      return {'mayorista': 0.0, 'minorista': 0.0};
    }
  }

  // ========== MÉTODOS DE CACHE ==========

  /// Obtiene ventas desde el cache local
  List<VentaModel> _getVentasFromCache() {
    final cachedVentas = _storageService.getCachedVentas();
    if (cachedVentas == null) return [];

    try {
      return cachedVentas.map((json) => VentaModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Limpia el cache de ventas
  Future<void> clearCache() async {
    await _storageService.remove('cache_ventas');
  }
}
