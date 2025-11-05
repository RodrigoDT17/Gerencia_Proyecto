import '../constants/app_constants.dart';

/// Clase con métodos de validación para formularios
class Validators {
  // ========== VALIDACIONES DE EMAIL ==========

  /// Valida formato de email
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El email es requerido';
    }

    final emailRegex = RegExp(AppConstants.emailPattern);
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingrese un email válido';
    }

    return null;
  }

  // ========== VALIDACIONES DE PASSWORD ==========

  /// Valida contraseña (mínimo 6 caracteres)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }

    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }

    return null;
  }

  /// Valida confirmación de contraseña
  static String? validatePasswordConfirm(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirme la contraseña';
    }

    if (value != password) {
      return 'Las contraseñas no coinciden';
    }

    return null;
  }

  // ========== VALIDACIONES DE NOMBRE ==========

  /// Valida nombre (no vacío, mínimo 2 caracteres)
  static String? validateName(String? value, {String fieldName = 'nombre'}) {
    if (value == null || value.trim().isEmpty) {
      return 'El $fieldName es requerido';
    }

    if (value.trim().length < 2) {
      return 'El $fieldName debe tener al menos 2 caracteres';
    }

    if (value.trim().length > 50) {
      return 'El $fieldName no puede exceder 50 caracteres';
    }

    // Solo letras y espacios
    final nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'El $fieldName solo puede contener letras';
    }

    return null;
  }

  // ========== VALIDACIONES DE CANTIDAD ==========

  /// Valida cantidad de huevos/productos
  static String? validateCantidad(String? value, {int? max}) {
    if (value == null || value.trim().isEmpty) {
      return 'La cantidad es requerida';
    }

    final cantidad = int.tryParse(value.trim());
    if (cantidad == null) {
      return 'Ingrese un número válido';
    }

    if (cantidad < AppConstants.cantidadMinimaLote) {
      return 'La cantidad mínima es ${AppConstants.cantidadMinimaLote}';
    }

    if (max != null && cantidad > max) {
      return 'La cantidad máxima disponible es $max';
    }

    if (cantidad > AppConstants.cantidadMaximaLote) {
      return 'La cantidad máxima es ${AppConstants.cantidadMaximaLote}';
    }

    return null;
  }

  // ========== VALIDACIONES DE PRECIO ==========

  /// Valida precio (decimal positivo)
  static String? validatePrecio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El precio es requerido';
    }

    final precio = double.tryParse(value.trim());
    if (precio == null) {
      return 'Ingrese un precio válido';
    }

    if (precio <= 0) {
      return 'El precio debe ser mayor a 0';
    }

    if (precio > 1000000) {
      return 'El precio es demasiado alto';
    }

    // Validar máximo 2 decimales
    if (value.contains('.') && value.split('.')[1].length > 2) {
      return 'Máximo 2 decimales';
    }

    return null;
  }

  // ========== VALIDACIONES DE FECHA ==========

  /// Valida que la fecha no esté vacía
  static String? validateFecha(DateTime? value, {String fieldName = 'fecha'}) {
    if (value == null) {
      return 'La $fieldName es requerida';
    }

    return null;
  }

  /// Valida fecha de caducidad (debe ser futura)
  static String? validateFechaCaducidad(DateTime? value) {
    if (value == null) {
      return 'La fecha de caducidad es requerida';
    }

    final hoy = DateTime.now();
    if (value.isBefore(hoy)) {
      return 'La fecha de caducidad debe ser futura';
    }

    // Validar que no sea muy lejana (máximo 1 año)
    final maxDate = hoy.add(Duration(days: AppConstants.diasMaximosCaducidad));
    if (value.isAfter(maxDate)) {
      return 'La fecha no puede ser mayor a 1 año';
    }

    return null;
  }

  /// Valida fecha de ingreso (no debe ser futura)
  static String? validateFechaIngreso(DateTime? value) {
    if (value == null) {
      return 'La fecha de ingreso es requerida';
    }

    final hoy = DateTime.now();
    if (value.isAfter(hoy)) {
      return 'La fecha de ingreso no puede ser futura';
    }

    return null;
  }

  // ========== VALIDACIONES DE SELECCIÓN ==========

  /// Valida que se haya seleccionado un valor
  static String? validateDropdown(String? value, {String fieldName = 'campo'}) {
    if (value == null || value.isEmpty) {
      return 'Seleccione un $fieldName';
    }

    return null;
  }

  /// Valida origen del producto
  static String? validateOrigen(String? value) {
    if (value == null || value.isEmpty) {
      return 'Seleccione el origen';
    }

    if (!AppConstants.origenesValidos.contains(value)) {
      return 'Origen no válido';
    }

    return null;
  }

  /// Valida tipo de venta
  static String? validateTipoVenta(String? value) {
    if (value == null || value.isEmpty) {
      return 'Seleccione el tipo de venta';
    }

    if (!AppConstants.tiposVentaValidos.contains(value)) {
      return 'Tipo de venta no válido';
    }

    return null;
  }

  /// Valida rol de usuario
  static String? validateRol(String? value) {
    if (value == null || value.isEmpty) {
      return 'Seleccione un rol';
    }

    if (!AppConstants.rolesValidos.contains(value)) {
      return 'Rol no válido';
    }

    return null;
  }

  // ========== VALIDACIONES DE TEXTO ==========

  /// Valida campo de texto genérico (no vacío)
  static String? validateRequired(String? value, {String fieldName = 'campo'}) {
    if (value == null || value.trim().isEmpty) {
      return 'El $fieldName es requerido';
    }

    return null;
  }

  /// Valida campo opcional con longitud máxima
  static String? validateOptionalText(String? value, {int maxLength = 200}) {
    if (value != null && value.trim().length > maxLength) {
      return 'Máximo $maxLength caracteres';
    }

    return null;
  }

  // ========== VALIDACIONES DE NÚMEROS ==========

  /// Valida número entero positivo
  static String? validatePositiveInt(
    String? value, {
    String fieldName = 'valor',
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'El $fieldName es requerido';
    }

    final numero = int.tryParse(value.trim());
    if (numero == null) {
      return 'Ingrese un número válido';
    }

    if (numero <= 0) {
      return 'El $fieldName debe ser mayor a 0';
    }

    return null;
  }

  /// Valida días de alerta
  static String? validateDiasAlerta(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Los días de alerta son requeridos';
    }

    final dias = int.tryParse(value.trim());
    if (dias == null) {
      return 'Ingrese un número válido';
    }

    if (dias < 1) {
      return 'Mínimo 1 día';
    }

    if (dias > 30) {
      return 'Máximo 30 días';
    }

    return null;
  }

  // ========== VALIDACIONES PERSONALIZADAS ==========

  /// Valida que el stock disponible sea suficiente para la venta
  static String? validateStockDisponible(
    int cantidadVenta,
    int stockDisponible,
  ) {
    if (cantidadVenta > stockDisponible) {
      return 'Stock insuficiente. Disponible: $stockDisponible';
    }
    return null;
  }

  /// Valida que un lote no esté caducado
  static String? validateLoteNoCaducado(DateTime fechaCaducidad) {
    if (DateTime.now().isAfter(fechaCaducidad)) {
      return 'Este lote ya ha caducado';
    }
    return null;
  }
}
