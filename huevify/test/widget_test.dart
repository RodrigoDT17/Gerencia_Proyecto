// Tests básicos para Huevify
// Para ejecutar: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:huevify/domain/entities/entities.dart';

void main() {
  group('LoteEntity Tests', () {
    test('Cálculo de días hasta caducidad', () {
      final lote = LoteEntity(
        fechaIngreso: DateTime.now(),
        cantidadInicial: 100,
        cantidadActual: 80,
        fechaCaducidad: DateTime.now().add(const Duration(days: 5)),
        origen: 'Costa',
        fechaCreacion: DateTime.now(),
      );

      expect(lote.diasHastaCaducidad, 5);
      expect(lote.proximoCaducar, isTrue);
      expect(lote.estaCaducado, isFalse);
    });

    test('Verificar stock disponible', () {
      final lote = LoteEntity(
        fechaIngreso: DateTime.now(),
        cantidadInicial: 100,
        cantidadActual: 50,
        fechaCaducidad: DateTime.now().add(const Duration(days: 10)),
        origen: 'Sierra',
        mermas: 10,
        fechaCreacion: DateTime.now(),
      );

      expect(lote.stockDisponible, 50);
      expect(lote.tieneStock, isTrue);
      expect(lote.puedeDescontar(30), isTrue);
      expect(lote.puedeDescontar(60), isFalse);
    });

    test('Porcentaje de consumo y mermas', () {
      final lote = LoteEntity(
        fechaIngreso: DateTime.now(),
        cantidadInicial: 100,
        cantidadActual: 70,
        fechaCaducidad: DateTime.now().add(const Duration(days: 15)),
        origen: 'Selva',
        mermas: 10,
        fechaCreacion: DateTime.now(),
      );

      expect(lote.porcentajeConsumido, 30.0);
      expect(lote.porcentajeMermas, 10.0);
    });
  });

  group('VentaEntity Tests', () {
    test('Verificar tipo de venta', () {
      final ventaMayorista = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: 150,
        tipoVenta: 'mayorista',
        precioUnitario: 0.45,
        precioTotal: 67.5,
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(ventaMayorista.isMayorista, isTrue);
      expect(ventaMayorista.isMinorista, isFalse);
      expect(ventaMayorista.isActiva, isTrue);
    });

    test('Cálculo de jabas vendidas', () {
      final venta = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: 90,
        tipoVenta: 'minorista',
        precioUnitario: 0.60,
        precioTotal: 54.0,
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(venta.jabasVendidas, 3.0);
    });

    test('Verificar coherencia de precio', () {
      final venta = VentaEntity(
        loteId: 1,
        usuarioId: 1,
        cantidad: 100,
        tipoVenta: 'mayorista',
        precioUnitario: 0.50,
        precioTotal: 50.0,
        fechaVenta: DateTime.now(),
        fechaCreacion: DateTime.now(),
      );

      expect(venta.esPrecioCoherente, isTrue);
    });
  });

  group('AlertaEntity Tests', () {
    test('Verificar tipo de alerta', () {
      final alertaCaducidad = AlertaEntity(
        tipo: 'caducidad',
        prioridad: 'alta',
        mensaje: 'Lote próximo a caducar',
        loteId: 1,
        fechaCreacion: DateTime.now(),
      );

      expect(alertaCaducidad.isCaducidad, isTrue);
      expect(alertaCaducidad.isStockMinimo, isFalse);
      expect(alertaCaducidad.isAlta, isTrue);
    });

    test('Nivel de urgencia numérico', () {
      final alertaAlta = AlertaEntity(
        tipo: 'stock_minimo',
        prioridad: 'alta',
        mensaje: 'Stock bajo',
        fechaCreacion: DateTime.now(),
      );

      final alertaMedia = AlertaEntity(
        tipo: 'stock_minimo',
        prioridad: 'media',
        mensaje: 'Stock medio',
        fechaCreacion: DateTime.now(),
      );

      expect(alertaAlta.nivelUrgencia, 1);
      expect(alertaMedia.nivelUrgencia, 2);
      expect(alertaAlta.nivelUrgencia < alertaMedia.nivelUrgencia, isTrue);
    });

    test('Verificar si alerta es pendiente', () {
      final alerta = AlertaEntity(
        tipo: 'caducidad',
        prioridad: 'alta',
        mensaje: 'Test',
        atendida: false,
        fechaCreacion: DateTime.now(),
      );

      expect(alerta.isPendiente, isTrue);
      expect(alerta.puedeAtenderse, isTrue);
    });
  });

  group('UserEntity Tests', () {
    test('Verificar roles de usuario', () {
      final admin = UserEntity(
        email: 'admin@huevify.com',
        nombreCompleto: 'Admin',
        rol: 'admin',
        fechaCreacion: DateTime.now(),
      );

      final vendedor = UserEntity(
        email: 'vendedor@huevify.com',
        nombreCompleto: 'Vendedor',
        rol: 'vendedor',
        fechaCreacion: DateTime.now(),
      );

      expect(admin.isAdmin, isTrue);
      expect(admin.isVendedor, isFalse);
      expect(vendedor.isAdmin, isFalse);
      expect(vendedor.isVendedor, isTrue);
    });

    test('Usuario activo por defecto', () {
      final usuario = UserEntity(
        email: 'test@huevify.com',
        nombreCompleto: 'Test User',
        rol: 'vendedor',
        fechaCreacion: DateTime.now(),
      );

      expect(usuario.activo, isTrue);
    });
  });
}
