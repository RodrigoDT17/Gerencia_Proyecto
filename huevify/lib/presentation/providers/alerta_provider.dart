import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/usecases.dart';

/// Provider para gestión de alertas
class AlertaProvider extends ChangeNotifier {
  final GetAlertasPendientesUseCase _getAlertasPendientesUseCase;
  final MarcarAlertaAtendidaUseCase _marcarAlertaAtendidaUseCase;

  AlertaProvider(
    this._getAlertasPendientesUseCase,
    this._marcarAlertaAtendidaUseCase,
  );

  // Estado
  List<AlertaEntity> _alertas = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<AlertaEntity> get alertas => _alertas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Total de alertas pendientes
  int get totalAlertasPendientes => _alertas.length;

  /// Alertas de prioridad alta
  List<AlertaEntity> get alertasAltas {
    return _alertas.where((a) => a.isAlta).toList();
  }

  /// Alertas de prioridad media
  List<AlertaEntity> get alertasMedias {
    return _alertas.where((a) => a.isMedia).toList();
  }

  /// Alertas de prioridad baja
  List<AlertaEntity> get alertasBajas {
    return _alertas.where((a) => a.isBaja).toList();
  }

  /// Alertas de caducidad
  List<AlertaEntity> get alertasCaducidad {
    return _alertas.where((a) => a.isCaducidad).toList();
  }

  /// Alertas de stock mínimo
  List<AlertaEntity> get alertasStockMinimo {
    return _alertas.where((a) => a.isStockMinimo).toList();
  }

  /// Hay alertas críticas (prioridad alta)
  bool get hayCriticas => alertasAltas.isNotEmpty;

  /// Carga las alertas pendientes
  Future<void> loadAlertasPendientes() async {
    print('🔔 AlertaProvider: Iniciando carga de alertas pendientes...');
    _setLoading(true);
    _errorMessage = null;

    try {
      final alertasObtenidas = await _getAlertasPendientesUseCase.execute();
      print(
        '✅ AlertaProvider: Alertas obtenidas del UseCase: ${alertasObtenidas.length}',
      );

      _alertas = alertasObtenidas;

      print('📊 AlertaProvider: Resumen de alertas:');
      print('   Total: ${_alertas.length}');
      print('   Altas: ${alertasAltas.length}');
      print('   Medias: ${alertasMedias.length}');
      print('   Bajas: ${alertasBajas.length}');
      print('   Caducidad: ${alertasCaducidad.length}');
      print('   Stock Mínimo: ${alertasStockMinimo.length}');

      if (_alertas.isNotEmpty) {
        print('   Primera alerta: ${_alertas[0].mensaje}');
      }

      _setLoading(false);
    } catch (e, stackTrace) {
      print('❌ AlertaProvider: Error al cargar alertas: $e');
      print('   StackTrace: $stackTrace');
      _errorMessage = 'Error al cargar alertas: ${e.toString()}';
      _alertas = []; // Limpiar alertas en caso de error
      _setLoading(false);
    }
  }

  /// Marca una alerta como atendida
  Future<bool> marcarAtendida(int alertaId) async {
    try {
      final success = await _marcarAlertaAtendidaUseCase.execute(alertaId);

      if (success) {
        // Remover de la lista local
        _alertas.removeWhere((a) => a.id == alertaId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Error al marcar alerta: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Limpia el mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
