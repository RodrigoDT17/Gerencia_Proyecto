import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/usecases.dart';

/// Provider para gestión de lotes
class LoteProvider extends ChangeNotifier {
  final GetLotesActivosUseCase _getLotesActivosUseCase;
  final CrearLoteUseCase _crearLoteUseCase;
  final RegistrarMermaUseCase _registrarMermaUseCase;

  LoteProvider(
    this._getLotesActivosUseCase,
    this._crearLoteUseCase,
    this._registrarMermaUseCase,
  );

  // Estado
  List<LoteEntity> _lotes = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  List<LoteEntity> get lotes => _lotes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Lotes ordenados por FIFO (más prioritarios primero)
  List<LoteEntity> get lotesFifo {
    final lotesActivos = _lotes.where((l) => l.disponibleVenta).toList();
    lotesActivos.sort((a, b) => a.prioridadFifo.compareTo(b.prioridadFifo));
    return lotesActivos;
  }

  /// Lotes próximos a caducar
  List<LoteEntity> get lotesProximosCaducar {
    return _lotes.where((l) => l.proximoCaducar).toList();
  }

  /// Stock total disponible
  int get stockTotal {
    final total = _lotes.fold(0, (sum, lote) => sum + lote.stockDisponible);
    print('📊 LoteProvider.stockTotal: $total jabas de ${_lotes.length} lotes');
    _lotes.forEach((lote) {
      print('  - Lote ${lote.id}: ${lote.stockDisponible} jabas');
    });
    return total;
  }

  /// Carga los lotes activos
  Future<void> loadLotes() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _lotes = await _getLotesActivosUseCase.execute();
      _setLoading(false);
    } catch (e) {
      _errorMessage = 'Error al cargar lotes: ${e.toString()}';
      _setLoading(false);
    }
  }

  /// Crea un nuevo lote
  Future<bool> crearLote({
    required DateTime fechaIngreso,
    required int cantidadInicial,
    required DateTime fechaCaducidad,
    required String origen,
    String? proveedor,
    double? precioCompra,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _crearLoteUseCase.execute(
        fechaIngreso: fechaIngreso,
        cantidadInicial: cantidadInicial,
        fechaCaducidad: fechaCaducidad,
        origen: origen,
        proveedor: proveedor,
        precioCompra: precioCompra,
      );

      if (result.isSuccess) {
        _successMessage = 'Lote creado exitosamente';
        await loadLotes(); // Recargar lista
        return true;
      } else {
        _errorMessage = result.error ?? 'Error al crear lote';
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error inesperado: ${e.toString()}';
      _setLoading(false);
      return false;
    }
  }

  /// Registra una merma en un lote
  Future<bool> registrarMerma({
    required int loteId,
    required int cantidad,
    String? motivo,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    try {
      final result = await _registrarMermaUseCase.execute(
        loteId: loteId,
        cantidad: cantidad,
        motivo: motivo,
      );

      if (result.isSuccess) {
        _successMessage = 'Merma registrada exitosamente';
        await loadLotes(); // Recargar lista
        return true;
      } else {
        _errorMessage = result.error ?? 'Error al registrar merma';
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
