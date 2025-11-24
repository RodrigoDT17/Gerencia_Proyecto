const mysql = require('mysql2/promise');

async function checkDashboardData() {
  const conn = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: '',
    database: 'huevify_db'
  });

  console.log('\n📊 ESTRUCTURA TABLA LOTES:');
  const [columns] = await conn.query('DESCRIBE lotes');
  console.table(columns);

  console.log('\n📊 LOTES ACTIVOS:');
  const [lotes] = await conn.query(
    'SELECT * FROM lotes ORDER BY id'
  );
  console.table(lotes);

  console.log('\n📦 STOCK TOTAL:');
  const [stockTotal] = await conn.query(
    'SELECT SUM(cantidad_actual) as stock_total FROM lotes'
  );
  console.log('Stock Total:', stockTotal[0].stock_total, 'jabas');

  console.log('\n📊 VENTAS HOY (2025-11-03):');
  const [ventas] = await conn.query(
    'SELECT id, fecha, tipo_venta, cantidad_jabas, precio_total FROM ventas WHERE fecha = "2025-11-03" ORDER BY id'
  );
  console.table(ventas);

  console.log('\n💰 RESUMEN VENTAS HOY:');
  const [resumen] = await conn.query(
    'SELECT COUNT(*) as total_ventas, SUM(cantidad_jabas) as total_jabas, SUM(precio_total) as total_ingresos FROM ventas WHERE fecha = "2025-11-03"'
  );
  console.table(resumen);

  await conn.end();
}

checkDashboardData().catch(console.error);
