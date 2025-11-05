const { pool } = require('./database');

async function initializeDatabase() {
  const connection = await pool.getConnection();
  
  try {
    console.log('🚀 Iniciando creación de tablas...');

    // Tabla usuarios
    await connection.query(`
      CREATE TABLE IF NOT EXISTS usuarios (
        id INT AUTO_INCREMENT PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        password_hash VARCHAR(255) NOT NULL,
        nombre VARCHAR(255) NOT NULL,
        rol VARCHAR(50) NOT NULL DEFAULT 'vendedor',
        activo BOOLEAN DEFAULT true,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_usuarios_email (email),
        INDEX idx_usuarios_rol (rol)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ Tabla usuarios creada');

    // Tabla lotes
    await connection.query(`
      CREATE TABLE IF NOT EXISTS lotes (
        id INT AUTO_INCREMENT PRIMARY KEY,
        codigo_lote VARCHAR(100) UNIQUE NOT NULL,
        fecha_recepcion DATE NOT NULL,
        fecha_caducidad DATE NOT NULL,
        cantidad_inicial INT NOT NULL CHECK (cantidad_inicial > 0),
        cantidad_actual INT NOT NULL CHECK (cantidad_actual >= 0),
        precio_compra DECIMAL(10,2) NOT NULL CHECK (precio_compra > 0),
        precio_venta_mayorista DECIMAL(10,2) NOT NULL CHECK (precio_venta_mayorista > 0),
        precio_venta_minorista DECIMAL(10,2) NOT NULL CHECK (precio_venta_minorista > 0),
        proveedor VARCHAR(255),
        stock_minimo INT DEFAULT 300,
        mermas INT DEFAULT 0,
        vendidos INT DEFAULT 0,
        usuario_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
        INDEX idx_lotes_fecha_caducidad (fecha_caducidad),
        INDEX idx_lotes_cantidad_actual (cantidad_actual),
        INDEX idx_lotes_codigo (codigo_lote),
        CONSTRAINT check_cantidad_coherente CHECK (cantidad_actual <= cantidad_inicial)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ Tabla lotes creada');

    // Tabla ventas
    await connection.query(`
      CREATE TABLE IF NOT EXISTS ventas (
        id INT AUTO_INCREMENT PRIMARY KEY,
        fecha DATE NOT NULL DEFAULT (CURRENT_DATE),
        hora TIME NOT NULL DEFAULT (CURRENT_TIME),
        tipo_venta VARCHAR(50) NOT NULL CHECK (tipo_venta IN ('mayorista', 'minorista')),
        cantidad_jabas INT NOT NULL CHECK (cantidad_jabas > 0),
        precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario > 0),
        precio_total DECIMAL(10,2) NOT NULL CHECK (precio_total > 0),
        cliente VARCHAR(255),
        lote_id INT,
        usuario_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (lote_id) REFERENCES lotes(id) ON DELETE SET NULL,
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
        INDEX idx_ventas_fecha (fecha DESC),
        INDEX idx_ventas_tipo (tipo_venta),
        INDEX idx_ventas_lote (lote_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ Tabla ventas creada');

    // Tabla alertas
    await connection.query(`
      CREATE TABLE IF NOT EXISTS alertas (
        id INT AUTO_INCREMENT PRIMARY KEY,
        tipo VARCHAR(50) NOT NULL CHECK (tipo IN ('caducidad', 'stock_minimo', 'sistema')),
        prioridad VARCHAR(50) NOT NULL DEFAULT 'media' CHECK (prioridad IN ('alta', 'media', 'baja')),
        mensaje TEXT NOT NULL,
        atendida BOOLEAN DEFAULT false,
        fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        fecha_atencion TIMESTAMP NULL,
        lote_id INT,
        usuario_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (lote_id) REFERENCES lotes(id) ON DELETE CASCADE,
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
        INDEX idx_alertas_atendida (atendida),
        INDEX idx_alertas_prioridad (prioridad),
        INDEX idx_alertas_tipo (tipo),
        INDEX idx_alertas_fecha (fecha_creacion DESC)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    `);
    console.log('✅ Tabla alertas creada');

    console.log('🎉 Base de datos inicializada correctamente');

  } catch (error) {
    console.error('❌ Error inicializando base de datos:', error);
    throw error;
  } finally {
    connection.release();
  }
}

// Ejecutar si se llama directamente
if (require.main === module) {
  initializeDatabase()
    .then(() => {
      console.log('✅ Proceso completado');
      process.exit(0);
    })
    .catch((error) => {
      console.error('❌ Error fatal:', error);
      process.exit(1);
    });
}

module.exports = { initializeDatabase };
