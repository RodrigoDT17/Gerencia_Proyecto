import 'package:flutter_test/flutter_test.dart';
import 'package:huevify/domain/entities/lote_entity.dart';
import 'package:huevify/domain/entities/venta_entity.dart';

void main() {
  group('Pruebas de Lógica de Negocio Huevify', () {
    
    // 1. PRUEBAS DE FIFO (First-In, First-Out)
    test('FIFO: Lotes antiguos deben tener mayor prioridad (menor valor de prioridadFifo)', () {
      final fechaAntigua = DateTime(2023, 10, 1);
      final fechaNueva = DateTime(2023, 10, 15);
      final fechaCaducada = DateTime(2023, 1, 1); // Caducado

      final loteAntiguo = LoteEntity(
        id: 1,
        fechaIngreso: fechaAntigua,
        cantidadInicial: 100,
        cantidadActual: 100,
        fechaCaducidad: DateTime(2026, 1, 1), // Futuro
        origen: 'Test',
        fechaCreacion: DateTime.now(),
      );

      final loteNuevo = LoteEntity(
        id: 2,
        fechaIngreso: fechaNueva,
        cantidadInicial: 100,
        cantidadActual: 100,
        fechaCaducidad: DateTime(2026, 2, 1), // Futuro
        origen: 'Test',
        fechaCreacion: DateTime.now(),
      );

      // Lote caducado debe tener prioridad muy baja (valor alto)
      final loteCaducado = LoteEntity(
        id: 3,
        fechaIngreso: fechaCaducada,
        cantidadInicial: 100,
        cantidadActual: 100,
        fechaCaducidad: DateTime(2023, 2, 1), // Ya pasó
        origen: 'Test',
        fechaCreacion: DateTime.now(),
      );

      // Verificar valores de prioridad
      expect(loteAntiguo.prioridadFifo < loteNuevo.prioridadFifo, isTrue, 
          reason: 'El lote antiguo debe tener menor valor de prioridad (salir antes)');
      
      expect(loteNuevo.prioridadFifo < loteCaducado.prioridadFifo, isTrue,
          reason: 'El lote nuevo debe tener mayor prioridad que uno caducado');

      // Verificar ordenamiento de lista
      final lotes = [loteNuevo, loteCaducado, loteAntiguo];
      lotes.sort((a, b) => a.prioridadFifo.compareTo(b.prioridadFifo));

      expect(lotes[0].id, 1, reason: 'El primero debe ser el lote antiguo (ID 1)');
      expect(lotes[1].id, 2, reason: 'El segundo debe ser el lote nuevo (ID 2)');
      expect(lotes[2].id, 3, reason: 'El último debe ser el lote caducado (ID 3)');
    });

    // 2. PRUEBAS DE RENTABILIDAD (Ganancia)
    test('Rentabilidad: El cálculo de ganancia debe ser correcto', () {
      const cantidad = 100;
      const precioVentaUnitario = 0.50; // S/ 0.50 por huevo
      const costoCompraUnitario = 0.30; // S/ 0.30 por huevo
      
      // Ganancia esperada por unidad: 0.20
      // Ganancia total esperada: 100 * 0.20 = 20.00

      final venta = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: cantidad,
        tipoVenta: 'minorista',
        precioUnitario: precioVentaUnitario,
        precioTotal: cantidad * precioVentaUnitario,
        costoUnitario: costoCompraUnitario, // Dato clave para rentabilidad
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(venta.ganancia, isNotNull);
      expect(venta.ganancia!, closeTo(20.0, 0.01));
    });

    test('Rentabilidad: Si no hay costo unitario, la ganancia es null', () {
      final ventaSinCosto = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: 100,
        tipoVenta: 'minorista',
        precioUnitario: 0.50,
        precioTotal: 50.0,
        costoUnitario: null, // Sin costo registrado
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(ventaSinCosto.ganancia, isNull);
    });

    test('Rentabilidad: Si la venta está anulada, la ganancia es null', () {
      final ventaAnulada = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: 100,
        tipoVenta: 'minorista',
        precioUnitario: 0.50,
        precioTotal: 50.0,
        costoUnitario: 0.30,
        anulada: true, // Venta anulada
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(ventaAnulada.ganancia, isNull);
    });
  });
}
