import '../../data/models/lote_model.dart';

/// Helper para implementar la lógica FIFO (First In, First Out)
/// Gestiona el orden de descuento de stock desde los lotes más antiguos
class FifoHelper {
  // ========== ORDENAMIENTO FIFO ==========

  /// Ordena lotes por fecha de ingreso (FIFO - más antiguo primero)
  static List<LoteModel> ordenarPorFIFO(List<LoteModel> lotes) {
    final lotesActivos = lotes
        .where((lote) => lote.activo && !lote.estaAgotado)
        .toList();

    lotesActivos.sort((a, b) => a.fechaIngreso.compareTo(b.fechaIngreso));

    return lotesActivos;
  }

  /// Ordena lotes por proximidad a caducidad (más próximo primero)
  static List<LoteModel> ordenarPorCaducidad(List<LoteModel> lotes) {
    final lotesActivos = lotes
        .where((lote) => lote.activo && !lote.estaAgotado)
        .toList();

    lotesActivos.sort((a, b) => a.fechaCaducidad.compareTo(b.fechaCaducidad));

    return lotesActivos;
  }

  /// Combina FIFO con prioridad de caducidad
  /// Primero ordena por caducidad próxima, luego por antigüedad
  static List<LoteModel> ordenarInteligente(
    List<LoteModel> lotes,
    int diasAlerta,
  ) {
    final lotesActivos = lotes
        .where((lote) => lote.activo && !lote.estaAgotado)
        .toList();

    // Separar lotes próximos a caducar
    final lotesPorCaducar = lotesActivos
        .where((lote) => lote.estaPorCaducar(diasAlerta))
        .toList();

    final lotesNormales = lotesActivos
        .where((lote) => !lote.estaPorCaducar(diasAlerta))
        .toList();

    // Ordenar cada grupo
    lotesPorCaducar.sort(
      (a, b) => a.fechaCaducidad.compareTo(b.fechaCaducidad),
    );
    lotesNormales.sort((a, b) => a.fechaIngreso.compareTo(b.fechaIngreso));

    // Combinar: primero los que están por caducar
    return [...lotesPorCaducar, ...lotesNormales];
  }

  // ========== DESCUENTO DE STOCK ==========

  /// Calcula qué lotes se afectarán al vender una cantidad
  /// Retorna lista de lotes con la cantidad a descontar de cada uno
  static List<DescuentoLote> calcularDescuentoPorFIFO({
    required List<LoteModel> lotes,
    required int cantidadAVender,
  }) {
    final lotesOrdenados = ordenarPorFIFO(lotes);
    final descuentos = <DescuentoLote>[];
    int cantidadRestante = cantidadAVender;

    for (final lote in lotesOrdenados) {
      if (cantidadRestante <= 0) break;

      final cantidadDisponible = lote.cantidadActual;
      if (cantidadDisponible <= 0) continue;

      final cantidadADescontar = cantidadRestante > cantidadDisponible
          ? cantidadDisponible
          : cantidadRestante;

      descuentos.add(
        DescuentoLote(
          loteId: lote.id!,
          cantidadDescontar: cantidadADescontar,
          cantidadAntes: lote.cantidadActual,
          cantidadDespues: lote.cantidadActual - cantidadADescontar,
        ),
      );

      cantidadRestante -= cantidadADescontar;
    }

    return descuentos;
  }

  /// Calcula descuento inteligente (prioriza lotes próximos a caducar)
  static List<DescuentoLote> calcularDescuentoInteligente({
    required List<LoteModel> lotes,
    required int cantidadAVender,
    required int diasAlerta,
  }) {
    final lotesOrdenados = ordenarInteligente(lotes, diasAlerta);
    final descuentos = <DescuentoLote>[];
    int cantidadRestante = cantidadAVender;

    for (final lote in lotesOrdenados) {
      if (cantidadRestante <= 0) break;

      final cantidadDisponible = lote.cantidadActual;
      if (cantidadDisponible <= 0) continue;

      final cantidadADescontar = cantidadRestante > cantidadDisponible
          ? cantidadDisponible
          : cantidadRestante;

      descuentos.add(
        DescuentoLote(
          loteId: lote.id!,
          cantidadDescontar: cantidadADescontar,
          cantidadAntes: lote.cantidadActual,
          cantidadDespues: lote.cantidadActual - cantidadADescontar,
        ),
      );

      cantidadRestante -= cantidadADescontar;
    }

    return descuentos;
  }

  // ========== VALIDACIONES ==========

  /// Valida si hay suficiente stock disponible
  static bool validarStockDisponible(
    List<LoteModel> lotes,
    int cantidadRequerida,
  ) {
    final stockTotal = calcularStockTotal(lotes);
    return stockTotal >= cantidadRequerida;
  }

  /// Calcula stock total disponible en todos los lotes activos
  static int calcularStockTotal(List<LoteModel> lotes) {
    return lotes
        .where((lote) => lote.activo && !lote.estaAgotado)
        .fold(0, (sum, lote) => sum + lote.cantidadActual);
  }

  /// Obtiene el lote más antiguo con stock disponible
  static LoteModel? obtenerLoteMasAntiguo(List<LoteModel> lotes) {
    final lotesOrdenados = ordenarPorFIFO(lotes);
    return lotesOrdenados.isNotEmpty ? lotesOrdenados.first : null;
  }

  /// Obtiene el lote más próximo a caducar con stock disponible
  static LoteModel? obtenerLoteProximoACaducar(List<LoteModel> lotes) {
    final lotesOrdenados = ordenarPorCaducidad(lotes);
    return lotesOrdenados.isNotEmpty ? lotesOrdenados.first : null;
  }

  // ========== REPORTES ==========

  /// Genera resumen de descuento FIFO para mostrar al usuario
  static String generarResumenDescuento(List<DescuentoLote> descuentos) {
    if (descuentos.isEmpty) {
      return 'No se descontará de ningún lote';
    }

    final buffer = StringBuffer();
    buffer.writeln('Descuento FIFO:');
    for (var i = 0; i < descuentos.length; i++) {
      final descuento = descuentos[i];
      buffer.writeln(
        '${i + 1}. Lote #${descuento.loteId}: ${descuento.cantidadDescontar} unidades '
        '(${descuento.cantidadAntes} → ${descuento.cantidadDespues})',
      );
    }
    return buffer.toString();
  }

  /// Calcula cantidad total a descontar
  static int calcularTotalDescuento(List<DescuentoLote> descuentos) {
    return descuentos.fold(0, (sum, d) => sum + d.cantidadDescontar);
  }

  /// Cuenta cuántos lotes se verán afectados
  static int contarLotesAfectados(List<DescuentoLote> descuentos) {
    return descuentos.length;
  }
}

/// Clase que representa un descuento de stock en un lote
class DescuentoLote {
  final int loteId;
  final int cantidadDescontar;
  final int cantidadAntes;
  final int cantidadDespues;

  DescuentoLote({
    required this.loteId,
    required this.cantidadDescontar,
    required this.cantidadAntes,
    required this.cantidadDespues,
  });

  bool get agotaLote => cantidadDespues == 0;

  @override
  String toString() {
    return 'DescuentoLote(loteId: $loteId, descontar: $cantidadDescontar, '
        'antes: $cantidadAntes, despues: $cantidadDespues)';
  }
}
