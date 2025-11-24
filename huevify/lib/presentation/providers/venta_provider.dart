import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/usecases.dart';

/// Provider para gestión de ventas
class VentaProvider extends ChangeNotifier {
  final RegistrarVentaUseCase _registrarVentaUseCase;
  final GetVentasDiariasUseCase _getVentasDiariasUseCase;

  VentaProvider(this._registrarVentaUseCase, this._getVentasDiariasUseCase);

  // Estado
  List<VentaEntity> _ventas = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  List<VentaEntity> get ventas => _ventas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Total vendido hoy (solo ventas activas)
  double get totalVendidoHoy {
    final total = _ventas
        .where((v) => v.isActiva)
        .fold(0.0, (sum, venta) => sum + venta.totalEfectivo);
    print(
      '📊 VentaProvider.totalVendidoHoy: S/ $total de ${_ventas.length} ventas',
    );
    return total;
  }

  /// Cantidad total vendida hoy
  int get cantidadVendidaHoy {
    final cantidad = _ventas
        .where((v) => v.isActiva)
        .fold(0, (sum, venta) => sum + venta.cantidad);
    print('📊 VentaProvider.cantidadVendidaHoy: $cantidad jabas');
    return cantidad;
  }

  /// Ganancia total hoy (solo ventas activas)
  double get gananciaTotalHoy {
    return _ventas
        .where((v) => v.isActiva)
        .fold(0.0, (sum, venta) => sum + (venta.ganancia ?? 0.0));
  }

  /// Ventas mayoristas hoy
  List<VentaEntity> get ventasMayoristas {
    return _ventas.where((v) => v.isMayorista && v.isActiva).toList();
  }

  /// Ventas minoristas hoy
  List<VentaEntity> get ventasMinoristas {
    return _ventas.where((v) => v.isMinorista && v.isActiva).toList();
  }

  /// Carga las ventas del día
  Future<void> loadVentasDiarias() async {
    print('🔄 VentaProvider: Iniciando carga de ventas diarias...');
    _setLoading(true);
    _errorMessage = null;

    try {
      final ventasObtenidas = await _getVentasDiariasUseCase.execute();
      print('✅ VentaProvider: Ventas obtenidas: ${ventasObtenidas.length}');
      _ventas = ventasObtenidas;
      _setLoading(false);
    } catch (e, stackTrace) {
      print('❌ VentaProvider: Error al cargar ventas: $e');
      print('❌ StackTrace: $stackTrace');
      _errorMessage = 'Error al cargar ventas: ${e.toString()}';
      _ventas = []; // Asegurar que esté vacía
      _setLoading(false);
    }
  }

  /// Registra una nueva venta
  Future<bool> registrarVenta({
    required int loteId,
    required int usuarioId,
    required int cantidad,
    required String tipoVenta,
    required double precioUnitario,
    String? cliente,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _registrarVentaUseCase.execute(
        loteId: loteId,
        usuarioId: usuarioId,
        cantidad: cantidad,
        tipoVenta: tipoVenta,
        precioUnitario: precioUnitario,
        cliente: cliente,
      );

      if (result.isSuccess) {
        final precioTotal = cantidad * precioUnitario;
        _successMessage =
            'Venta registrada: S/ ${precioTotal.toStringAsFixed(2)}';
        await loadVentasDiarias(); // Recargar lista
        return true;
      } else {
        _errorMessage = result.error ?? 'Error al registrar venta';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error inesperado: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  /// Limpia mensajes
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
