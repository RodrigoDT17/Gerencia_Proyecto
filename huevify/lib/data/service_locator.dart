import 'package:huevify/data/data.dart';

/// Clase Singleton para gestionar instancias de servicios y repositorios
/// Facilita el acceso a los servicios desde cualquier parte de la app
class ServiceLocator {
  static ServiceLocator? _instance;

  // Servicios
  late final ApiService _apiService;
  late final StorageService _storageService;

  // Repositorios
  late final AuthRepository _authRepository;
  late final LoteRepository _loteRepository;
  late final VentaRepository _ventaRepository;
  late final AlertaRepository _alertaRepository;
  late final ConfiguracionRepository _configuracionRepository;
  late final ReporteRepository _reporteRepository;

  ServiceLocator._();

  /// Obtiene la instancia singleton
  static Future<ServiceLocator> getInstance() async {
    _instance ??= ServiceLocator._();
    await _instance!._initialize();
    return _instance!;
  }

  /// Inicializa todos los servicios y repositorios
  Future<void> _initialize() async {
    // Inicializar servicios
    _apiService = ApiService();
    _storageService = await StorageService.getInstance();

    // Inicializar repositorios
    _authRepository = AuthRepository(
      apiService: _apiService,
      storageService: _storageService,
    );

    _loteRepository = LoteRepository(
      apiService: _apiService,
      storageService: _storageService,
    );

    _ventaRepository = VentaRepository(
      apiService: _apiService,
      storageService: _storageService,
    );

    _alertaRepository = AlertaRepository(
      apiService: _apiService,
      storageService: _storageService,
    );

    _configuracionRepository = ConfiguracionRepository(
      apiService: _apiService,
      storageService: _storageService,
    );

    _reporteRepository = ReporteRepository(_apiService);

    // Restaurar sesión si existe
    await _restoreSession();
  }

  /// Restaura la sesión del usuario si existe un token guardado
  Future<void> _restoreSession() async {
    final token = _storageService.getAuthToken();
    if (token != null) {
      _apiService.setAuthToken(token);
    }
  }

  // ========== GETTERS PÚBLICOS ==========

  /// Servicio de API REST
  ApiService get apiService => _apiService;

  /// Servicio de almacenamiento local
  StorageService get storageService => _storageService;

  /// Repositorio de autenticación
  AuthRepository get authRepository => _authRepository;

  /// Repositorio de lotes
  LoteRepository get loteRepository => _loteRepository;

  /// Repositorio de ventas
  VentaRepository get ventaRepository => _ventaRepository;

  /// Repositorio de alertas
  AlertaRepository get alertaRepository => _alertaRepository;

  /// Repositorio de configuración
  ConfiguracionRepository get configuracionRepository =>
      _configuracionRepository;

  /// Repositorio de reportes
  ReporteRepository get reporteRepository => _reporteRepository;

  // ========== LIMPIEZA ==========

  /// Limpia todos los caches
  Future<void> clearAllCaches() async {
    await _loteRepository.clearCache();
    await _ventaRepository.clearCache();
    await _alertaRepository.clearCache();
    await _configuracionRepository.clearCache();
  }

  /// Cierra todos los servicios
  void dispose() {
    _apiService.dispose();
  }
}

/// Ejemplo de uso en la aplicación:
/// 
/// ```dart
/// // En main.dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   
///   // Inicializar service locator
///   final serviceLocator = await ServiceLocator.getInstance();
///   
///   runApp(MyApp());
/// }
/// 
/// // En cualquier parte de la app
/// final authRepo = (await ServiceLocator.getInstance()).authRepository;
/// final result = await authRepo.login(
///   email: 'user@example.com',
///   password: 'password123',
/// );
/// 
/// if (result.isSuccess) {
///   print('Login exitoso: ${result.user!.nombreCompleto}');
/// } else {
///   print('Error: ${result.error}');
/// }
/// ```
