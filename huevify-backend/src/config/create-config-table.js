const { pool } = require('./database');

async function createConfigTable() {
    const connection = await pool.getConnection();

    try {
        console.log('🚀 Iniciando creación de tabla configuracion...');

        // Crear tabla configuracion
        await connection.query(`
      CREATE TABLE IF NOT EXISTS configuracion (
        id INT AUTO_INCREMENT PRIMARY KEY,
        stock_minimo INT DEFAULT 300,
        dias_alerta_caducidad INT DEFAULT 7,
        nombre_empresa VARCHAR(255) DEFAULT 'Huevify',
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
        console.log('✅ Tabla configuracion creada (si no existía)');

        // Verificar si hay datos
        const [rows] = await connection.query('SELECT COUNT(*) as count FROM configuracion');

        if (rows[0].count === 0) {
            console.log('📝 Insertando configuración por defecto...');
            await connection.query(`
        INSERT INTO configuracion (stock_minimo, dias_alerta_caducidad, nombre_empresa)
        VALUES (300, 7, 'Huevify')
      `);
            console.log('✅ Configuración por defecto insertada');
        } else {
            console.log('ℹ️ La configuración ya existe, no se realizaron cambios');
        }

        console.log('🎉 Proceso completado exitosamente');

    } catch (error) {
        console.error('❌ Error creando tabla configuracion:', error);
        throw error;
    } finally {
        connection.release();
        process.exit(0);
    }
}

createConfigTable();
