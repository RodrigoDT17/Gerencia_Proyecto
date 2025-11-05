import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/constants.dart';

/// Repositorio para operaciones de configuración
class ConfiguracionRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  ConfiguracionRepository({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // ========== OBTENER CONFIGURACIÓN ==========

  /// Obtiene la configuración actual del sistema
  Future<ConfiguracionModel?> getConfiguracion() async {
    try {
      final response = await _apiService.get(ApiConstants.configuracion);

      if (response.isSuccess) {
        final config = ConfiguracionModel.fromJson(response.data);

        // Guardar en cache
        await _storageService.saveConfig(config.toJson());

        return config;
      } else {
        // Retornar desde cache o valores por defecto
        return _getConfigFromCache() ?? ConfiguracionModel.defaults();
      }
    } catch (e) {
      return _getConfigFromCache() ?? ConfiguracionModel.defaults();
    }
  }

  // ========== ACTUALIZAR CONFIGURACIÓN ==========

  /// Actualiza la configuración del sistema
  Future<ConfiguracionModel?> updateConfiguracion(
    ConfiguracionModel config,
  ) async {
    try {
      final endpoint = config.id != null
          ? ApiConstants.configuracionById(config.id!)
          : ApiConstants.configuracion;

      final response = config.id != null
          ? await _apiService.put(endpoint, body: config.toJson())
          : await _apiService.post(endpoint, body: config.toJson());

      if (response.isSuccess) {
        final updatedConfig = ConfiguracionModel.fromJson(response.data);

        // Actualizar cache
        await _storageService.saveConfig(updatedConfig.toJson());

        return updatedConfig;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========== PARÁMETROS ESPECÍFICOS ==========

  /// Actualiza solo el stock mínimo
  Future<bool> updateStockMinimo(int stockMinimo) async {
    try {
      final config = await getConfiguracion();
      if (config == null) return false;

      final updatedConfig = config.copyWith(
        stockMinimo: stockMinimo,
        fechaActualizacion: DateTime.now(),
      );

      final result = await updateConfiguracion(updatedConfig);
      return result != null;
    } catch (e) {
      return false;
    }
  }

  /// Actualiza solo los días de alerta de caducidad
  Future<bool> updateDiasAlertaCaducidad(int dias) async {
    try {
      final config = await getConfiguracion();
      if (config == null) return false;

      final updatedConfig = config.copyWith(
        diasAlertaCaducidad: dias,
        fechaActualizacion: DateTime.now(),
      );

      final result = await updateConfiguracion(updatedConfig);
      return result != null;
    } catch (e) {
      return false;
    }
  }

  /// Actualiza solo el nombre de la empresa
  Future<bool> updateNombreEmpresa(String nombre) async {
    try {
      final config = await getConfiguracion();
      if (config == null) return false;

      final updatedConfig = config.copyWith(
        nombreEmpresa: nombre,
        fechaActualizacion: DateTime.now(),
      );

      final result = await updateConfiguracion(updatedConfig);
      return result != null;
    } catch (e) {
      return false;
    }
  }

  // ========== MÉTODOS DE CACHE ==========

  /// Obtiene configuración desde el cache local
  ConfiguracionModel? _getConfigFromCache() {
    final cachedConfig = _storageService.getConfig();
    if (cachedConfig == null) return null;

    try {
      return ConfiguracionModel.fromJson(cachedConfig);
    } catch (e) {
      return null;
    }
  }

  /// Limpia el cache de configuración
  Future<void> clearCache() async {
    await _storageService.remove('app_config');
  }

  // ========== RESTAURAR VALORES POR DEFECTO ==========

  /// Restaura la configuración a valores por defecto
  Future<ConfiguracionModel?> restoreDefaults() async {
    final defaultConfig = ConfiguracionModel.defaults();
    return await updateConfiguracion(defaultConfig);
  }
}
