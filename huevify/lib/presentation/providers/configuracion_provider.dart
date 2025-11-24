import 'package:flutter/foundation.dart';
import '../../domain/usecases/configuracion/configuracion_usecases.dart';
import '../../domain/entities/entities.dart';

class ConfiguracionProvider extends ChangeNotifier {
  final GetConfiguracionUseCase _getConfiguracionUseCase;
  final UpdateStockMinimoUseCase _updateStockMinimoUseCase;

  ConfiguracionProvider(
    this._getConfiguracionUseCase,
    this._updateStockMinimoUseCase,
  );

  // Estado
  ConfiguracionEntity? _configuracion;
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  // Getters
  ConfiguracionEntity? get configuracion => _configuracion;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // Stock mínimo actual (o default 100)
  int get stockMinimo => _configuracion?.stockMinimo ?? 100;

  /// Cargar configuración inicial
  Future<void> loadConfiguracion() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _getConfiguracionUseCase.execute();
      
      if (result != null) {
        _configuracion = result;
      } else {
        // Si es null, puede ser que no haya configuración o hubo error
        // Asumimos que si falla el caso de uso devuelve null
        _error = 'No se pudo cargar la configuración';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar stock mínimo
  Future<bool> updateStockMinimo(int nuevoStock) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final result = await _updateStockMinimoUseCase.execute(nuevoStock);
      
      if (result.isSuccess) {
        // Actualizar estado local si fue exitoso
        if (_configuracion != null) {
          _configuracion = _configuracion!.copyWith(stockMinimo: nuevoStock);
        }
        _successMessage = 'Configuración guardada correctamente';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
