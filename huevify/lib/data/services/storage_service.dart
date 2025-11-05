import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Servicio para almacenamiento local usando SharedPreferences
/// Maneja el cache y persistencia de datos en el dispositivo
class StorageService {
  static StorageService? _instance;
  static SharedPreferences? _preferences;

  StorageService._();

  /// Singleton instance
  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _preferences ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // ========== OPERACIONES BÁSICAS ==========

  /// Guarda un string
  Future<bool> setString(String key, String value) async {
    return await _preferences!.setString(key, value);
  }

  /// Obtiene un string
  String? getString(String key) {
    return _preferences!.getString(key);
  }

  /// Guarda un int
  Future<bool> setInt(String key, int value) async {
    return await _preferences!.setInt(key, value);
  }

  /// Obtiene un int
  int? getInt(String key) {
    return _preferences!.getInt(key);
  }

  /// Guarda un bool
  Future<bool> setBool(String key, bool value) async {
    return await _preferences!.setBool(key, value);
  }

  /// Obtiene un bool
  bool? getBool(String key) {
    return _preferences!.getBool(key);
  }

  /// Guarda un double
  Future<bool> setDouble(String key, double value) async {
    return await _preferences!.setDouble(key, value);
  }

  /// Obtiene un double
  double? getDouble(String key) {
    return _preferences!.getDouble(key);
  }

  /// Guarda una lista de strings
  Future<bool> setStringList(String key, List<String> value) async {
    return await _preferences!.setStringList(key, value);
  }

  /// Obtiene una lista de strings
  List<String>? getStringList(String key) {
    return _preferences!.getStringList(key);
  }

  // ========== OPERACIONES AVANZADAS ==========

  /// Guarda un objeto como JSON
  Future<bool> setObject(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    return await setString(key, jsonString);
  }

  /// Obtiene un objeto desde JSON
  Map<String, dynamic>? getObject(String key) {
    final jsonString = getString(key);
    if (jsonString == null) return null;

    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Guarda una lista de objetos como JSON
  Future<bool> setObjectList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    final jsonString = jsonEncode(value);
    return await setString(key, jsonString);
  }

  /// Obtiene una lista de objetos desde JSON
  List<Map<String, dynamic>>? getObjectList(String key) {
    final jsonString = getString(key);
    if (jsonString == null) return null;

    try {
      final list = jsonDecode(jsonString) as List;
      return list.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      return null;
    }
  }

  // ========== OPERACIONES DE ELIMINACIÓN ==========

  /// Elimina un valor por key
  Future<bool> remove(String key) async {
    return await _preferences!.remove(key);
  }

  /// Elimina todos los valores
  Future<bool> clear() async {
    return await _preferences!.clear();
  }

  /// Verifica si existe una key
  bool containsKey(String key) {
    return _preferences!.containsKey(key);
  }

  /// Obtiene todas las keys almacenadas
  Set<String> getKeys() {
    return _preferences!.getKeys();
  }

  // ========== MÉTODOS ESPECÍFICOS DE HUEVIFY ==========

  /// Guarda el token de autenticación
  Future<bool> saveAuthToken(String token) async {
    return await setString('auth_token', token);
  }

  /// Obtiene el token de autenticación
  String? getAuthToken() {
    return getString('auth_token');
  }

  /// Elimina el token de autenticación
  Future<bool> removeAuthToken() async {
    return await remove('auth_token');
  }

  /// Guarda los datos del usuario actual
  Future<bool> saveUserData(Map<String, dynamic> userData) async {
    return await setObject('user_data', userData);
  }

  /// Obtiene los datos del usuario actual
  Map<String, dynamic>? getUserData() {
    return getObject('user_data');
  }

  /// Elimina los datos del usuario
  Future<bool> removeUserData() async {
    return await remove('user_data');
  }

  /// Guarda la configuración de la app
  Future<bool> saveConfig(Map<String, dynamic> config) async {
    return await setObject('app_config', config);
  }

  /// Obtiene la configuración de la app
  Map<String, dynamic>? getConfig() {
    return getObject('app_config');
  }

  /// Guarda el timestamp de última actualización
  Future<bool> saveLastUpdateTime(DateTime time) async {
    return await setString('last_update', time.toIso8601String());
  }

  /// Obtiene el timestamp de última actualización
  DateTime? getLastUpdateTime() {
    final timeString = getString('last_update');
    if (timeString == null) return null;

    try {
      return DateTime.parse(timeString);
    } catch (e) {
      return null;
    }
  }

  /// Cierra sesión (limpia datos de autenticación)
  Future<bool> logout() async {
    await removeAuthToken();
    await removeUserData();
    return true;
  }

  /// Verifica si el usuario está autenticado
  bool isAuthenticated() {
    return getAuthToken() != null;
  }

  // ========== CACHE DE DATOS ==========

  /// Guarda cache de lotes
  Future<bool> cacheLotes(List<Map<String, dynamic>> lotes) async {
    return await setObjectList('cache_lotes', lotes);
  }

  /// Obtiene cache de lotes
  List<Map<String, dynamic>>? getCachedLotes() {
    return getObjectList('cache_lotes');
  }

  /// Guarda cache de ventas
  Future<bool> cacheVentas(List<Map<String, dynamic>> ventas) async {
    return await setObjectList('cache_ventas', ventas);
  }

  /// Obtiene cache de ventas
  List<Map<String, dynamic>>? getCachedVentas() {
    return getObjectList('cache_ventas');
  }

  /// Guarda cache de alertas
  Future<bool> cacheAlertas(List<Map<String, dynamic>> alertas) async {
    return await setObjectList('cache_alertas', alertas);
  }

  /// Obtiene cache de alertas
  List<Map<String, dynamic>>? getCachedAlertas() {
    return getObjectList('cache_alertas');
  }

  /// Limpia todo el cache
  Future<void> clearCache() async {
    await remove('cache_lotes');
    await remove('cache_ventas');
    await remove('cache_alertas');
  }
}
