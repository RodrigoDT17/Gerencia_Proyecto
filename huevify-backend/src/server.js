require('dotenv').config();
const app = require('./app');
const { pool } = require('./config/database');
const { iniciarScheduler } = require('./utils/scheduler');

const PORT = process.env.PORT || 3000;

// Verificar conexión a la base de datos antes de iniciar
const startServer = async () => {
  try {
    // Test de conexión
    await pool.query('SELECT NOW()');
    console.log('✅ Conexión a MySQL exitosa');

    // Iniciar servidor
    app.listen(PORT, () => {
      console.log('═══════════════════════════════════════');
      console.log('🥚  HUEVIFY API SERVER');
      console.log('═══════════════════════════════════════');
      console.log(`🚀 Servidor corriendo en puerto ${PORT}`);
      console.log(`📍 URL: http://localhost:${PORT}`);
      console.log(`🌍 Entorno: ${process.env.NODE_ENV || 'development'}`);
      console.log(`💾 Base de datos: ${process.env.DB_NAME || 'huevify_db'}`);
      console.log('═══════════════════════════════════════');
      console.log('📚 Endpoints disponibles:');
      console.log('   POST   /api/auth/login');
      console.log('   GET    /api/auth/me');
      console.log('   GET    /api/lotes');
      console.log('   POST   /api/lotes');
      console.log('   POST   /api/lotes/:id/merma');
      console.log('   GET    /api/ventas/diarias');
      console.log('   POST   /api/ventas');
      console.log('   GET    /api/alertas');
      console.log('   PUT    /api/alertas/:id/atender');
      console.log('   POST   /api/alertas/verificar');
      console.log('═══════════════════════════════════════');
      console.log('💡 Presiona Ctrl+C para detener el servidor');
      console.log('');
      
      // Iniciar scheduler de alertas automáticas
      iniciarScheduler();
    });

  } catch (error) {
    console.error('❌ Error al iniciar el servidor:', error);
    console.error('');
    console.error('Posibles causas:');
    console.error('1. MySQL (XAMPP) no está corriendo');
    console.error('2. Credenciales incorrectas en .env');
    console.error('3. Base de datos no existe (ejecuta: npm run init-db)');
    console.error('');
    process.exit(1);
  }
};

// Manejo de señales de terminación
process.on('SIGINT', async () => {
  console.log('\n\n🛑 Señal de interrupción recibida');
  console.log('⏳ Cerrando conexiones...');
  
  await pool.end();
  console.log('✅ Conexiones cerradas');
  console.log('👋 Servidor detenido correctamente\n');
  
  process.exit(0);
});

process.on('SIGTERM', async () => {
  console.log('\n\n🛑 Señal de terminación recibida');
  await pool.end();
  process.exit(0);
});

// Iniciar
startServer();
