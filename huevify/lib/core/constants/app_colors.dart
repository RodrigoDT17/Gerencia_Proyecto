import 'package:flutter/material.dart';

/// Paleta de colores de la aplicación Huevify
class AppColors {
  // ========== COLORES PRINCIPALES ==========
  // Naranja - representa los huevos
  static const Color primary = Color(0xFFFF9800);
  static const Color primaryDark = Color(0xFFF57C00);
  static const Color primaryLight = Color(0xFFFFB74D);

  // Complementarios
  static const Color secondary = Color(0xFF4CAF50); // Verde - frescura
  static const Color secondaryDark = Color(0xFF388E3C);
  static const Color secondaryLight = Color(0xFF81C784);

  static const Color accent = Color(0xFFFFEB3B); // Amarillo - yema de huevo
  static const Color accentDark = Color(0xFFFBC02D);

  // ========== COLORES DE ESTADO ==========
  static const Color success = Color(0xFF4CAF50); // Verde
  static const Color warning = Color(0xFFFF9800); // Naranja
  static const Color error = Color(0xFFF44336); // Rojo
  static const Color info = Color(0xFF2196F3); // Azul

  // ========== COLORES DE FONDO ==========
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF212121);

  // ========== COLORES DE TEXTO ==========
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textHint = Color(0xFF9E9E9E);

  // ========== COLORES DE PRIORIDAD ==========
  static const Color prioridadAlta = Color(0xFFF44336); // Rojo
  static const Color prioridadMedia = Color(0xFFFF9800); // Naranja
  static const Color prioridadBaja = Color(0xFF4CAF50); // Verde

  // ========== COLORES DE ORIGEN ==========
  static const Color origenCosta = Color(0xFF03A9F4); // Azul - mar
  static const Color origenSierra = Color(0xFF795548); // Marrón - montañas
  static const Color origenSelva = Color(0xFF4CAF50); // Verde - vegetación

  // ========== COLORES DE TIPO DE VENTA ==========
  static const Color ventaMayorista = Color(0xFF9C27B0); // Púrpura
  static const Color ventaMinorista = Color(0xFF2196F3); // Azul

  // ========== COLORES DE GRÁFICOS ==========
  static const List<Color> chartColors = [
    Color(0xFFFF9800), // Naranja
    Color(0xFF4CAF50), // Verde
    Color(0xFF2196F3), // Azul
    Color(0xFFF44336), // Rojo
    Color(0xFF9C27B0), // Púrpura
    Color(0xFFFFEB3B), // Amarillo
    Color(0xFF00BCD4), // Cian
    Color(0xFFFF5722), // Naranja profundo
  ];

  // ========== COLORES DE BORDER ==========
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFFBDBDBD);
  static const Color borderLight = Color(0xFFF5F5F5);

  // ========== COLORES DE SOMBRA ==========
  static const Color shadow = Color(0x1A000000); // Negro con 10% opacidad
  static const Color shadowDark = Color(0x33000000); // Negro con 20% opacidad

  // ========== COLORES DE OVERLAY ==========
  static const Color overlay = Color(0x80000000); // Negro con 50% opacidad
  static const Color overlayLight = Color(0x40000000); // Negro con 25% opacidad

  // ========== DEGRADADOS ==========
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF66BB6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [warning, Color(0xFFFFB74D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ========== MÉTODOS ÚTILES ==========

  /// Obtener color según prioridad
  static Color getPriorityColor(String prioridad) {
    switch (prioridad.toLowerCase()) {
      case 'alta':
        return prioridadAlta;
      case 'media':
        return prioridadMedia;
      case 'baja':
        return prioridadBaja;
      default:
        return textSecondary;
    }
  }

  /// Obtener color según origen
  static Color getOrigenColor(String origen) {
    switch (origen.toLowerCase()) {
      case 'costa':
        return origenCosta;
      case 'sierra':
        return origenSierra;
      case 'selva':
        return origenSelva;
      default:
        return textSecondary;
    }
  }

  /// Obtener color según tipo de venta
  static Color getVentaColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'mayorista':
        return ventaMayorista;
      case 'minorista':
        return ventaMinorista;
      default:
        return textSecondary;
    }
  }

  /// Obtener color según porcentaje de stock
  static Color getStockColor(double porcentaje) {
    if (porcentaje >= 50) return success;
    if (porcentaje >= 20) return warning;
    return error;
  }

  /// Obtener color según días para caducidad
  static Color getCaducidadColor(int dias) {
    if (dias > 7) return success;
    if (dias > 3) return warning;
    return error;
  }
}
