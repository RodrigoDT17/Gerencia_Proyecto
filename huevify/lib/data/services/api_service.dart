import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/constants/constants.dart';

/// Servicio base para comunicación con la API REST
/// Maneja todas las peticiones HTTP y errores comunes
class ApiService {
  final http.Client _client;
  String? _authToken;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Establece el token de autenticación
  void setAuthToken(String token) {
    _authToken = token;
  }

  /// Limpia el token de autenticación
  void clearAuthToken() {
    _authToken = null;
  }

  /// Obtiene los headers con o sin autenticación
  Map<String, String> _getHeaders({bool requiresAuth = true}) {
    if (requiresAuth && _authToken != null) {
      return ApiConstants.authHeaders(_authToken!);
    }
    return ApiConstants.defaultHeaders;
  }

  // ========== MÉTODOS HTTP ==========

  /// GET - Obtener datos
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requiresAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      final headers = _getHeaders(requiresAuth: requiresAuth);

      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.error(ApiConstants.errorConexion);
    } on http.ClientException {
      return ApiResponse.error(ApiConstants.errorTimeout);
    } catch (e) {
      return ApiResponse.error('${ApiConstants.errorGeneral}: $e');
    }
  }

  /// POST - Crear datos
  Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = _getHeaders(requiresAuth: requiresAuth);
      final jsonBody = body != null ? jsonEncode(body) : null;

      final response = await _client
          .post(uri, headers: headers, body: jsonBody)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.error(ApiConstants.errorConexion);
    } on http.ClientException {
      return ApiResponse.error(ApiConstants.errorTimeout);
    } catch (e) {
      return ApiResponse.error('${ApiConstants.errorGeneral}: $e');
    }
  }

  /// PUT - Actualizar datos
  Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = _getHeaders(requiresAuth: requiresAuth);
      final jsonBody = body != null ? jsonEncode(body) : null;

      final response = await _client
          .put(uri, headers: headers, body: jsonBody)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.error(ApiConstants.errorConexion);
    } on http.ClientException {
      return ApiResponse.error(ApiConstants.errorTimeout);
    } catch (e) {
      return ApiResponse.error('${ApiConstants.errorGeneral}: $e');
    }
  }

  /// DELETE - Eliminar datos
  Future<ApiResponse> delete(
    String endpoint, {
    bool requiresAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final headers = _getHeaders(requiresAuth: requiresAuth);

      final response = await _client
          .delete(uri, headers: headers)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResponse.error(ApiConstants.errorConexion);
    } on http.ClientException {
      return ApiResponse.error(ApiConstants.errorTimeout);
    } catch (e) {
      return ApiResponse.error('${ApiConstants.errorGeneral}: $e');
    }
  }

  // ========== MÉTODOS AUXILIARES ==========

  /// Construye la URI completa con query params
  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final url = '${ApiConstants.baseUrl}$endpoint';
    final uri = Uri.parse(url);

    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }

    return uri;
  }

  /// Maneja la respuesta HTTP y retorna ApiResponse
  ApiResponse _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    // Respuestas exitosas
    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) {
        return ApiResponse.success(null);
      }

      try {
        final data = jsonDecode(response.body);
        return ApiResponse.success(data);
      } catch (e) {
        return ApiResponse.error('Error al procesar respuesta: $e');
      }
    }

    // Manejo de errores por código de estado
    switch (statusCode) {
      case ApiConstants.statusBadRequest:
        return _handleBadRequest(response);

      case ApiConstants.statusUnauthorized:
        clearAuthToken();
        return ApiResponse.error(
          ApiConstants.errorNoAutorizado,
          statusCode: statusCode,
        );

      case ApiConstants.statusForbidden:
        return ApiResponse.error(
          ApiConstants.errorPermisos,
          statusCode: statusCode,
        );

      case ApiConstants.statusNotFound:
        return ApiResponse.error(
          ApiConstants.errorNoEncontrado,
          statusCode: statusCode,
        );

      case ApiConstants.statusInternalError:
        return ApiResponse.error(
          ApiConstants.errorServidor,
          statusCode: statusCode,
        );

      default:
        return ApiResponse.error(
          'Error ${statusCode}: ${response.body}',
          statusCode: statusCode,
        );
    }
  }

  /// Maneja errores 400 (Bad Request) con detalles del servidor
  ApiResponse _handleBadRequest(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      final message = data['message'] ?? data['error'] ?? 'Datos inválidos';
      return ApiResponse.error(message, statusCode: response.statusCode);
    } catch (e) {
      return ApiResponse.error(
        'Datos inválidos',
        statusCode: response.statusCode,
      );
    }
  }

  /// Cierra el cliente HTTP
  void dispose() {
    _client.close();
  }
}

/// Clase para encapsular respuestas de la API
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final int? statusCode;

  ApiResponse({required this.success, this.data, this.error, this.statusCode});

  /// Constructor para respuestas exitosas
  factory ApiResponse.success(dynamic data) {
    return ApiResponse(success: true, data: data);
  }

  /// Constructor para respuestas con error
  factory ApiResponse.error(String error, {int? statusCode}) {
    return ApiResponse(success: false, error: error, statusCode: statusCode);
  }

  /// Verifica si la respuesta fue exitosa
  bool get isSuccess => success;

  /// Verifica si hubo un error
  bool get isError => !success;

  @override
  String toString() {
    if (success) {
      return 'ApiResponse(success: true, data: $data)';
    } else {
      return 'ApiResponse(success: false, error: $error, statusCode: $statusCode)';
    }
  }
}
