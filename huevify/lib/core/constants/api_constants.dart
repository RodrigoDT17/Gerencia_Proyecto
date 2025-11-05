/// Constantes relacionadas con la API REST
class ApiConstants {
  // ========== BASE URL ==========
  // URL para dispositivo físico (celular) - Usar IP de la PC
  //static const String baseUrl = 'http://192.168.1.200:3000/api'; wifi MONTY
  //static const String baseUrl = 'http://192.168.1.41:3000/api'; // Wifi Monty2
  static const String baseUrl = 'http://192.168.18.23:3000/api'; // Wifi Rodrigo 
  // Para emulador Android usar: 'http://10.0.2.2:3000/api'
  // Para Chrome/navegador usar: 'http://localhost:3000/api'
  // En producción, usar la URL del servidor desplegado
  // static const String baseUrl = 'https://api.huevify.com/api';

  // ========== TIMEOUT ==========
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ========== ENDPOINTS - AUTENTICACIÓN ==========
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String validateToken = '/auth/validate';

  // ========== ENDPOINTS - USUARIOS ==========
  static const String usuarios = '/usuarios';
  static String usuarioById(int id) => '/usuarios/$id';
  static const String usuarioActual = '/usuarios/me';

  // ========== ENDPOINTS - LOTES ==========
  static const String lotes = '/lotes';
  static String loteById(int id) => '/lotes/$id';
  static const String lotesActivos = '/lotes/activos';
  static const String lotesPorCaducar = '/lotes/por-caducar';
  static String registrarMerma(int id) => '/lotes/$id/merma';
  static String descontarStock(int id) => '/lotes/$id/descontar';

  // ========== ENDPOINTS - VENTAS ==========
  static const String ventas = '/ventas';
  static String ventaById(int id) => '/ventas/$id';
  static String anularVenta(int id) => '/ventas/$id/anular';
  static const String ventasDiarias = '/ventas/diarias';
  static const String ventasSemanales = '/ventas/semanales';
  static const String ventasPorFecha = '/ventas/por-fecha';

  // ========== ENDPOINTS - ALERTAS ==========
  static const String alertas = '/alertas';
  static String alertaById(int id) => '/alertas/$id';
  static const String alertasPendientes = '/alertas/pendientes';
  static String marcarAtendida(int id) => '/alertas/$id/atender';
  static const String generarAlertas = '/alertas/generar';

  // ========== ENDPOINTS - CONFIGURACIÓN ==========
  static const String configuracion = '/configuracion';
  static String configuracionById(int id) => '/configuracion/$id';

  // ========== ENDPOINTS - REPORTES ==========
  static const String reporteInventario = '/reportes/inventario';
  static const String reporteVentas = '/reportes/ventas';
  static const String reporteRentabilidad = '/reportes/rentabilidad';
  static const String reporteDashboard = '/reportes/dashboard';

  // ========== HEADERS ==========
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> authHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };

  // ========== STATUS CODES ==========
  static const int statusOk = 200;
  static const int statusCreated = 201;
  static const int statusNoContent = 204;
  static const int statusBadRequest = 400;
  static const int statusUnauthorized = 401;
  static const int statusForbidden = 403;
  static const int statusNotFound = 404;
  static const int statusInternalError = 500;

  // ========== MENSAJES DE ERROR ==========
  static const String errorConexion =
      'Error de conexión. Verifique su internet.';
  static const String errorTimeout =
      'Tiempo de espera agotado. Intente nuevamente.';
  static const String errorServidor =
      'Error en el servidor. Intente más tarde.';
  static const String errorNoAutorizado =
      'No autorizado. Inicie sesión nuevamente.';
  static const String errorPermisos = 'No tiene permisos para esta acción.';
  static const String errorNoEncontrado = 'Recurso no encontrado.';
  static const String errorGeneral = 'Ocurrió un error inesperado.';
}
