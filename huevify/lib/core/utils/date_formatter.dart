import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Utilidades para formateo de fechas
class DateFormatter {
  // ========== FORMATEO DE FECHAS ==========

  /// Formatea fecha a formato corto: dd/MM/yyyy
  static String formatShortDate(DateTime date) {
    return DateFormat(AppConstants.formatoFechaCorta, 'es').format(date);
  }

  /// Formatea fecha a formato largo: dd/MM/yyyy HH:mm
  static String formatLongDate(DateTime date) {
    return DateFormat(AppConstants.formatoFechaLarga, 'es').format(date);
  }

  /// Formatea fecha completa: Lunes, 01 enero 2025
  static String formatFullDate(DateTime date) {
    return DateFormat(AppConstants.formatoFechaCompleta, 'es').format(date);
  }

  /// Formatea solo la hora: HH:mm
  static String formatTime(DateTime date) {
    return DateFormat(AppConstants.formatoHora, 'es').format(date);
  }

  /// Formatea fecha para API (ISO 8601)
  static String formatForApi(DateTime date) {
    return date.toIso8601String();
  }

  // ========== PARSEO DE FECHAS ==========

  /// Convierte string ISO a DateTime
  static DateTime? parseFromApi(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Convierte string formato dd/MM/yyyy a DateTime
  static DateTime? parseShortDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateFormat(AppConstants.formatoFechaCorta, 'es').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // ========== CÁLCULOS DE FECHAS ==========

  /// Calcula días entre dos fechas
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }

  /// Calcula días restantes hasta una fecha (desde hoy)
  static int daysUntil(DateTime date) {
    return daysBetween(DateTime.now(), date);
  }

  /// Calcula días desde una fecha (hasta hoy)
  static int daysSince(DateTime date) {
    return daysBetween(date, DateTime.now());
  }

  // ========== VALIDACIONES DE FECHAS ==========

  /// Verifica si una fecha es hoy
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Verifica si una fecha es ayer
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  /// Verifica si una fecha está en esta semana
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return date.isAfter(startOfWeek) && date.isBefore(endOfWeek);
  }

  /// Verifica si una fecha está en el pasado
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Verifica si una fecha está en el futuro
  static bool isFuture(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  // ========== FORMATO RELATIVO ==========

  /// Formatea fecha de manera relativa: "Hoy", "Ayer", "Hace 3 días"
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = daysBetween(date, now);

    if (isToday(date)) {
      return 'Hoy';
    } else if (isYesterday(date)) {
      return 'Ayer';
    } else if (difference <= 7) {
      return 'Hace $difference días';
    } else if (difference <= 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? 'Hace 1 semana' : 'Hace $weeks semanas';
    } else if (difference <= 365) {
      final months = (difference / 30).floor();
      return months == 1 ? 'Hace 1 mes' : 'Hace $months meses';
    } else {
      final years = (difference / 365).floor();
      return years == 1 ? 'Hace 1 año' : 'Hace $years años';
    }
  }

  /// Formatea días restantes de manera legible
  static String formatDaysRemaining(int days) {
    if (days == 0) {
      return 'Hoy';
    } else if (days == 1) {
      return 'Mañana';
    } else if (days < 0) {
      return 'Caducado hace ${days.abs()} días';
    } else if (days <= 7) {
      return 'En $days días';
    } else if (days <= 30) {
      final weeks = (days / 7).floor();
      return weeks == 1 ? 'En 1 semana' : 'En $weeks semanas';
    } else {
      final months = (days / 30).floor();
      return months == 1 ? 'En 1 mes' : 'En $months meses';
    }
  }

  // ========== UTILIDADES ADICIONALES ==========

  /// Obtiene el primer día del mes
  static DateTime getFirstDayOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  /// Obtiene el último día del mes
  static DateTime getLastDayOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0);
  }

  /// Obtiene el primer día de la semana (lunes)
  static DateTime getFirstDayOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  /// Obtiene el último día de la semana (domingo)
  static DateTime getLastDayOfWeek(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  /// Limpia hora de una fecha (00:00:00)
  static DateTime clearTime(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Añade días a una fecha
  static DateTime addDays(DateTime date, int days) {
    return date.add(Duration(days: days));
  }

  /// Resta días a una fecha
  static DateTime subtractDays(DateTime date, int days) {
    return date.subtract(Duration(days: days));
  }
}
