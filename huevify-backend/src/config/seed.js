const bcrypt = require('bcryptjs');
const { pool } = require('./database');

async function seedDatabase() {
  const connection = await pool.getConnection();
  
  try {
    console.log('🌱 Iniciando seed de datos...');

    // 1. Crear usuarios
    const adminPassword = await bcrypt.hash('admin123', 10);
    const vendedorPassword = await bcrypt.hash('vendedor123', 10);

    await connection.query(`
      INSERT IGNORE INTO usuarios (email, password_hash, nombre, rol) 
      VALUES 
        ('admin@huevify.com', ?, 'Administrador', 'admin'),
        ('vendedor@huevify.com', ?, 'Vendedor Principal', 'vendedor')
    `, [adminPassword, vendedorPassword]);

    console.log('✅ Usuarios creados');

    // 2. Crear lotes de ejemplo
    await connection.query(`
      INSERT IGNORE INTO lotes (
        codigo_lote, 
        fecha_recepcion, 
        fecha_caducidad, 
        cantidad_inicial, 
        cantidad_actual,
        precio_compra,
        precio_venta_mayorista,
        precio_venta_minorista,
        proveedor,
        stock_minimo,
        usuario_id
      ) VALUES 
        (
          'LOTE-2025-001', 
          DATE_SUB(CURDATE(), INTERVAL 5 DAY),
          DATE_ADD(CURDATE(), INTERVAL 10 DAY),
          2000,
          1500,
          8.50,
          10.00,
          12.00,
          'Granja San Juan',
          300,
          1
        ),
        (
          'LOTE-2025-002',
          DATE_SUB(CURDATE(), INTERVAL 2 DAY),
          DATE_ADD(CURDATE(), INTERVAL 20 DAY),
          1800,
          1800,
          8.00,
          9.50,
          11.50,
          'Avícola El Porvenir',
          300,
          1
        ),
        (
          'LOTE-2025-003',
          DATE_SUB(CURDATE(), INTERVAL 15 DAY),
          DATE_ADD(CURDATE(), INTERVAL 5 DAY),
          1500,
          200,
          9.00,
          10.50,
          12.50,
          'Granja San Juan',
          300,
          1
        ),
        (
          'LOTE-2025-004',
          CURDATE(),
          DATE_ADD(CURDATE(), INTERVAL 25 DAY),
          2500,
          2500,
          7.80,
          9.00,
          11.00,
          'Huevos del Valle',
          300,
          2
        )
    `);

    console.log('✅ Lotes creados');

    // 3. Crear ventas de ejemplo
    await connection.query(`
      INSERT INTO ventas (
        fecha,
        hora,
        tipo_venta,
        cantidad_jabas,
        precio_unitario,
        precio_total,
        cliente,
        lote_id,
        usuario_id
      ) VALUES
        (
          DATE_SUB(CURDATE(), INTERVAL 2 DAY),
          '09:30:00',
          'mayorista',
          50,
          10.00,
          500.00,
          'Bodega Los Andes',
          1,
          2
        ),
        (
          DATE_SUB(CURDATE(), INTERVAL 2 DAY),
          '14:15:00',
          'minorista',
          10,
          12.00,
          120.00,
          'Cliente particular',
          1,
          2
        ),
        (
          DATE_SUB(CURDATE(), INTERVAL 1 DAY),
          '10:00:00',
          'mayorista',
          80,
          10.50,
          840.00,
          'Supermercado Central',
          3,
          2
        ),
        (
          CURDATE(),
          '11:30:00',
          'minorista',
          5,
          12.50,
          62.50,
          NULL,
          3,
          2
        ),
        (
          CURDATE(),
          '16:45:00',
          'mayorista',
          100,
          9.00,
          900.00,
          'Distribuidora Regional',
          4,
          2
        )
    `);

    console.log('✅ Ventas creadas');

    // 4. Actualizar stock de lotes según ventas
    await connection.query(`
      UPDATE lotes SET 
        vendidos = 60,
        cantidad_actual = 1440
      WHERE codigo_lote = 'LOTE-2025-001'
    `);

    await connection.query(`
      UPDATE lotes SET 
        vendidos = 1215,
        mermas = 85,
        cantidad_actual = 200
      WHERE codigo_lote = 'LOTE-2025-003'
    `);

    await connection.query(`
      UPDATE lotes SET 
        vendidos = 100,
        cantidad_actual = 2400
      WHERE codigo_lote = 'LOTE-2025-004'
    `);

    console.log('✅ Stock de lotes actualizado');

    // 5. Crear alertas de ejemplo
    await connection.query(`
      INSERT INTO alertas (
        tipo,
        prioridad,
        mensaje,
        atendida,
        lote_id,
        usuario_id
      ) VALUES
        (
          'caducidad',
          'alta',
          '⚠️ El lote LOTE-2025-003 está próximo a caducar (5 días restantes)',
          false,
          3,
          1
        ),
        (
          'stock_minimo',
          'media',
          '📉 El lote LOTE-2025-003 está por debajo del stock mínimo (200/300 jabas)',
          false,
          3,
          1
        ),
        (
          'caducidad',
          'media',
          '⏰ El lote LOTE-2025-001 caduca en 10 días',
          false,
          1,
          1
        ),
        (
          'sistema',
          'baja',
          'ℹ️ Nuevo lote LOTE-2025-004 registrado exitosamente',
          true,
          4,
          2
        )
    `);

    console.log('✅ Alertas creadas');
    console.log('🎉 Seed completado exitosamente');

    // Mostrar resumen
    const [usuarios] = await connection.query('SELECT COUNT(*) as count FROM usuarios');
    const [lotes] = await connection.query('SELECT COUNT(*) as count FROM lotes');
    const [ventas] = await connection.query('SELECT COUNT(*) as count FROM ventas');
    const [alertas] = await connection.query('SELECT COUNT(*) as count FROM alertas');

    console.log('\n📊 Resumen de datos:');
    console.log(`   👥 Usuarios: ${usuarios[0].count}`);
    console.log(`   📦 Lotes: ${lotes[0].count}`);
    console.log(`   💰 Ventas: ${ventas[0].count}`);
    console.log(`   🔔 Alertas: ${alertas[0].count}`);

  } catch (error) {
    console.error('❌ Error en seed:', error);
    throw error;
  } finally {
    connection.release();
  }
}

// Ejecutar si se llama directamente
if (require.main === module) {
  seedDatabase()
    .then(() => {
      console.log('✅ Proceso completado');
      process.exit(0);
    })
    .catch((error) => {
      console.error('❌ Error fatal:', error);
      process.exit(1);
    });
}

module.exports = { seedDatabase };
