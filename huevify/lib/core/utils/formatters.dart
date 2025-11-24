import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Utilidades de formateo de datos
class Formatters {
  // ========== FORMATEO DE NÚMEROS ==========

  /// Formatea cantidad con separadores de miles: 1000 -> 1,000
  static String formatCantidad(int cantidad) {
    final formatter = NumberFormat('#,##0', 'es');
    return formatter.format(cantidad);
  }

  /// Formatea número decimal: 1234.56 -> 1,234.56
  static String formatDecimal(double numero, {int decimales = 2}) {
    final formatter = NumberFormat('#,##0.${'0' * decimales}', 'es');
    return formatter.format(numero);
  }

  // ========== FORMATEO DE MONEDA ==========

  /// Formatea precio con símbolo de moneda: 100.50 -> S/ 100.50
  static String formatPrecio(double precio) {
    final formatter = NumberFormat('#,##0.00', 'es');
    return '${AppConstants.monedaSimbolo} ${formatter.format(precio)}';
  }

  /// Formatea precio sin símbolo: 100.50 -> 100.50
  static String formatPrecioSinSimbolo(double precio) {
    final formatter = NumberFormat('#,##0.00', 'es');
    return formatter.format(precio);
  }

  // ========== FORMATEO DE PORCENTAJES ==========

  /// Formatea porcentaje: 0.75 -> 75%
  static String formatPorcentaje(double porcentaje, {int decimales = 0}) {
    final formatter = NumberFormat('#,##0.${'0' * decimales}', 'es');
    return '${formatter.format(porcentaje)}%';
  }

  /// Calcula y formatea porcentaje: (25, 100) -> 25%
  static String calcularPorcentaje(int valor, int total, {int decimales = 0}) {
    if (total == 0) return '0%';
    final porcentaje = (valor / total) * 100;
    return formatPorcentaje(porcentaje, decimales: decimales);
  }

  // ========== FORMATEO DE TEXTO ==========

  /// Capitaliza primera letra de cada palabra
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  /// Capitaliza solo la primera letra del texto completo
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Convierte texto a mayúsculas
  static String toUpperCase(String text) {
    return text.toUpperCase();
  }

  /// Convierte texto a minúsculas
  static String toLowerCase(String text) {
    return text.toLowerCase();
  }

  /// Trunca texto y añade "..." si excede longitud
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // ========== FORMATEO DE UNIDADES ==========

  /// Convierte huevos a jabas: 60 huevos -> 2 jabas
  static String formatHuevosAJabas(int huevos) {
    final jabas = huevos ~/ AppConstants.huevosPorJaba;
    final huevosRestantes = huevos % AppConstants.huevosPorJaba;

    if (jabas == 0) {
      return '$huevos huevos';
    } else if (huevosRestantes == 0) {
      return '$jabas ${jabas == 1 ? 'jaba' : 'jabas'}';
    } else {
      return '$jabas ${jabas == 1 ? 'jaba' : 'jabas'} + $huevosRestantes huevos';
    }
  }

  /// Formatea cantidad con unidad: 100 -> "100 huevos"
  static String formatConUnidad(int cantidad, {bool usarJabas = false}) {
    if (usarJabas && cantidad >= AppConstants.huevosPorJaba) {
      return formatHuevosAJabas(cantidad);
    }
    return '$cantidad ${cantidad == 1 ? 'huevo' : 'huevos'}';
  }

  // ========== FORMATEO DE ETIQUETAS ==========

  /// Formatea rol para mostrar: "administrador" -> "Administrador"
  static String formatRol(String rol) {
    return capitalize(rol);
  }

  /// Formatea tipo de venta: "mayorista" -> "Mayorista"
  static String formatTipoVenta(String tipo) {
    return capitalize(tipo);
  }

  /// Formatea origen: "costa" -> "Costa"
  static String formatOrigen(String origen) {
    return capitalize(origen);
  }

  /// Formatea prioridad con emoji
  static String formatPrioridad(String prioridad) {
    switch (prioridad.toLowerCase()) {
      case 'alta':
        return '🔴 Alta';
      case 'media':
        return '🟡 Media';
      case 'baja':
        return '🟢 Baja';
      default:
        return capitalize(prioridad);
    }
  }

  // ========== FORMATEO DE ESTADO ==========

  /// Formatea estado de lote
  static String formatEstadoLote(bool activo, bool agotado, bool caducado) {
    if (caducado) return '⚫ Caducado';
    if (agotado) return '🔴 Agotado';
    if (activo) return '🟢 Activo';
    return '⚫ Inactivo';
  }

  /// Formatea disponibilidad de stock
  static String formatDisponibilidad(int cantidad, int total) {
    final porcentaje = total > 0 ? (cantidad / total) * 100 : 0;
    if (porcentaje >= 70) return '🟢 Excelente';
    if (porcentaje >= 40) return '🟡 Medio';
    if (porcentaje >= 20) return '🟠 Bajo';
    return '🔴 Crítico';
  }

  // ========== FORMATEO DE RANGOS ==========

  /// Formatea rango de fechas: "01/11/2025 - 10/11/2025"
  static String formatRangoFechas(DateTime inicio, DateTime fin) {
    final formatter = DateFormat(AppConstants.formatoFechaCorta, 'es');
    return '${formatter.format(inicio)} - ${formatter.format(fin)}';
  }

  /// Formatea rango de cantidades: "100 - 500 unidades"
  static String formatRangoCantidades(int min, int max) {
    return '${formatCantidad(min)} - ${formatCantidad(max)} unidades';
  }

  // ========== FORMATEO DE MÉTRICAS ==========

  /// Formatea número grande a forma compacta: 1500 -> "1.5K"
  static String formatCompacto(int numero) {
    if (numero >= 1000000) {
      return '${(numero / 1000000).toStringAsFixed(1)}M';
    } else if (numero >= 1000) {
      return '${(numero / 1000).toStringAsFixed(1)}K';
    }
    return numero.toString();
  }

  /// Formatea velocidad de venta: ventas/día
  static String formatVelocidadVenta(int ventas, int dias) {
    if (dias == 0) return '0/día';
    final velocidad = ventas / dias;
    return '${velocidad.toStringAsFixed(1)}/día';
  }

  // ========== VALIDACIÓN Y LIMPIEZA ==========

  /// Limpia y formatea input de precio
  static String cleanPrecioInput(String input) {
    // Eliminar caracteres no numéricos excepto punto
    return input.replaceAll(RegExp(r'[^\d.]'), '');
  }

  /// Limpia y formatea input de cantidad
  static String cleanCantidadInput(String input) {
    // Eliminar caracteres no numéricos
    return input.replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Limpia espacios extras del texto
  static String cleanText(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
