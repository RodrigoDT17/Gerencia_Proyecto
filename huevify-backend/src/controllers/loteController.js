const { pool } = require('../config/database');

// GET /api/lotes
const getLotes = async (req, res) => {
  try {
    const { filtro } = req.query; // todos, fifo, proximos_caducar

    let query = `
      SELECT 
        l.*,
        u.nombre as usuario_nombre,
        (l.cantidad_actual / l.cantidad_inicial * 100) as porcentaje_disponible,
        DATEDIFF(l.fecha_caducidad, CURDATE()) as dias_hasta_caducidad
      FROM lotes l
      LEFT JOIN usuarios u ON l.usuario_id = u.id
    `;

    let orderBy = ' ORDER BY l.fecha_caducidad ASC'; // Default FIFO

    if (filtro === 'proximos_caducar') {
      const diasAlerta = process.env.DIAS_ALERTA_CADUCIDAD || 7;
      query += ` WHERE l.fecha_caducidad <= DATE_ADD(CURDATE(), INTERVAL ${diasAlerta} DAY)`;
    }

    query += orderBy;

    const [rows] = await pool.query(query);

    // Formatear números para Flutter
    const lotesFormateados = rows.map(lote => ({
      ...lote,
      precio_compra: lote.precio_compra ? parseFloat(lote.precio_compra) : null,
      precio_venta_mayorista: lote.precio_venta_mayorista ? parseFloat(lote.precio_venta_mayorista) : null,
      precio_venta_minorista: lote.precio_venta_minorista ? parseFloat(lote.precio_venta_minorista) : null,
      stock_minimo: lote.stock_minimo ? parseInt(lote.stock_minimo) : null,
      cantidad_inicial: lote.cantidad_inicial ? parseInt(lote.cantidad_inicial) : null,
      cantidad_actual: lote.cantidad_actual ? parseInt(lote.cantidad_actual) : null,
      mermas: lote.mermas ? parseInt(lote.mermas) : 0,
      vendidos: lote.vendidos ? parseInt(lote.vendidos) : 0,
      porcentaje_disponible: lote.porcentaje_disponible ? parseFloat(lote.porcentaje_disponible) : null,
      dias_hasta_caducidad: lote.dias_hasta_caducidad ? parseInt(lote.dias_hasta_caducidad) : null,
    }));

    res.json({
      lotes: lotesFormateados,
      total: lotesFormateados.length
    });

  } catch (error) {
    console.error('Error en getLotes:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudieron obtener los lotes' 
    });
  }
};

// POST /api/lotes
const createLote = async (req, res) => {
  try {
    console.log('📦 Body recibido:', JSON.stringify(req.body, null, 2));
    
    // Aceptar tanto camelCase como snake_case
    const codigoLote = req.body.codigoLote || req.body.codigo_lote || `LOTE-${Date.now()}`;
    const fechaRecepcion = req.body.fechaRecepcion || req.body.fecha_recepcion;
    const fechaCaducidad = req.body.fechaCaducidad || req.body.fecha_caducidad;
    const cantidadInicial = req.body.cantidadInicial || req.body.cantidad_inicial;
    const precioCompra = req.body.precioCompra || req.body.precio_compra || 8.5;
    const precioVentaMayorista = req.body.precioVentaMayorista || req.body.precio_venta_mayorista || 10.0;
    const precioVentaMinorista = req.body.precioVentaMinorista || req.body.precio_venta_minorista || 12.0;
    const proveedor = req.body.proveedor || 'Sin especificar';
    const stockMinimo = req.body.stockMinimo || req.body.stock_minimo || process.env.STOCK_MINIMO_DEFAULT || 300;

    // Validaciones
    if (!fechaRecepcion || !fechaCaducidad || !cantidadInicial) {
      console.log('❌ Campos faltantes:', {
        fechaRecepcion: !!fechaRecepcion,
        fechaCaducidad: !!fechaCaducidad,
        cantidadInicial: !!cantidadInicial
      });
      return res.status(400).json({ 
        error: 'Campos incompletos',
        message: 'Fecha de recepción, fecha de caducidad y cantidad son requeridos' 
      });
    }

    // Validar que fecha de caducidad sea posterior a fecha de recepción
    if (new Date(fechaCaducidad) <= new Date(fechaRecepcion)) {
      return res.status(400).json({ 
        error: 'Fechas inválidas',
        message: 'La fecha de caducidad debe ser posterior a la fecha de recepción' 
      });
    }

    // Verificar si el código de lote ya existe (solo si se proporcionó uno personalizado)
    if (req.body.codigoLote || req.body.codigo_lote) {
      const [existingLote] = await pool.query(
        'SELECT id FROM lotes WHERE codigo_lote = ?',
        [codigoLote]
      );

      if (existingLote.length > 0) {
        return res.status(409).json({ 
          error: 'Código duplicado',
          message: 'Ya existe un lote con este código' 
        });
      }
    }

    console.log('✅ Insertando lote:', {
      codigoLote,
      fechaRecepcion,
      fechaCaducidad,
      cantidadInicial,
      precioCompra,
      precioVentaMayorista,
      precioVentaMinorista,
      proveedor,
      stockMinimo
    });

    // Insertar lote
    const [result] = await pool.query(
      `INSERT INTO lotes (
        codigo_lote, fecha_recepcion, fecha_caducidad, 
        cantidad_inicial, cantidad_actual,
        precio_compra, precio_venta_mayorista, precio_venta_minorista,
        proveedor, stock_minimo, usuario_id
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        codigoLote,
        fechaRecepcion,
        fechaCaducidad,
        cantidadInicial,
        cantidadInicial,
        precioCompra,
        precioVentaMayorista,
        precioVentaMinorista,
        proveedor || null,
        stockMinimo || process.env.STOCK_MINIMO_DEFAULT || 300,
        req.user.userId
      ]
    );

    const loteId = result.insertId;

    // Crear alerta de nuevo lote (opcional)
    await pool.query(
      `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
       VALUES ('sistema', 'baja', ?, ?, ?)`,
      [
        `✅ Nuevo lote ${codigoLote} registrado (${cantidadInicial} jabas)`,
        loteId,
        req.user.userId
      ]
    );

    // Verificar si el nuevo lote necesita alerta de caducidad
    const diasRestantes = Math.floor((new Date(fechaCaducidad) - new Date()) / (1000 * 60 * 60 * 24));
    
    if (diasRestantes <= 14) {
      let prioridad = 'baja';
      if (diasRestantes <= 7) prioridad = 'alta';
      else if (diasRestantes <= 14) prioridad = 'media';

      const mensajeCaducidad = diasRestantes === 0 
        ? `⚠️ ¡URGENTE! El lote ${codigoLote} caduca HOY`
        : diasRestantes === 1
          ? `⚠️ El lote ${codigoLote} caduca MAÑANA`
          : `⏰ El lote ${codigoLote} caduca en ${diasRestantes} días`;

      await pool.query(
        `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
         VALUES ('caducidad', ?, ?, ?, ?)`,
        [prioridad, mensajeCaducidad, loteId, req.user.userId]
      );
      console.log(`🔔 Alerta de caducidad creada para nuevo lote: ${codigoLote} (${prioridad})`);
    }

    // Obtener el lote completo que acabamos de crear
    const [loteCreado] = await pool.query(
      'SELECT * FROM lotes WHERE id = ?',
      [loteId]
    );

    const loteRespuesta = loteCreado[0];
    
    // Convertir strings numéricos a números para Flutter
    const loteFormateado = {
      ...loteRespuesta,
      precio_compra: loteRespuesta.precio_compra ? parseFloat(loteRespuesta.precio_compra) : null,
      precio_venta_mayorista: loteRespuesta.precio_venta_mayorista ? parseFloat(loteRespuesta.precio_venta_mayorista) : null,
      precio_venta_minorista: loteRespuesta.precio_venta_minorista ? parseFloat(loteRespuesta.precio_venta_minorista) : null,
      stock_minimo: loteRespuesta.stock_minimo ? parseInt(loteRespuesta.stock_minimo) : null,
      cantidad_inicial: loteRespuesta.cantidad_inicial ? parseInt(loteRespuesta.cantidad_inicial) : null,
      cantidad_actual: loteRespuesta.cantidad_actual ? parseInt(loteRespuesta.cantidad_actual) : null,
      mermas: loteRespuesta.mermas ? parseInt(loteRespuesta.mermas) : 0,
      vendidos: loteRespuesta.vendidos ? parseInt(loteRespuesta.vendidos) : 0,
    };
    
    console.log('✅ Lote creado exitosamente:', loteFormateado);
    console.log('📤 Enviando respuesta:', JSON.stringify(loteFormateado, null, 2));

    res.status(201).json(loteFormateado);

  } catch (error) {
    console.error('❌ Error en createLote:', error);
    console.error('Stack:', error.stack);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo crear el lote',
      details: error.message
    });
  }
};

// POST /api/lotes/:id/merma
const registrarMerma = async (req, res) => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();

    const { id } = req.params;
    const { cantidad, motivo } = req.body;

    if (!cantidad || cantidad <= 0) {
      await connection.rollback();
      return res.status(400).json({ 
        error: 'Cantidad inválida',
        message: 'La cantidad debe ser mayor a 0' 
      });
    }

    // Obtener lote actual
    const [loteResult] = await connection.query(
      'SELECT * FROM lotes WHERE id = ?',
      [id]
    );

    if (loteResult.length === 0) {
      await connection.rollback();
      return res.status(404).json({ 
        error: 'Lote no encontrado',
        message: 'El lote especificado no existe' 
      });
    }

    const lote = loteResult[0];

    // Validar stock disponible
    if (lote.cantidad_actual < cantidad) {
      await connection.rollback();
      return res.status(400).json({ 
        error: 'Stock insuficiente',
        message: `Solo hay ${lote.cantidad_actual} jabas disponibles` 
      });
    }

    // Actualizar lote
    await connection.query(
      `UPDATE lotes 
       SET cantidad_actual = cantidad_actual - ?,
           mermas = mermas + ?
       WHERE id = ?`,
      [cantidad, cantidad, id]
    );

    // Crear alerta de merma
    await connection.query(
      `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
       VALUES ('sistema', 'media', ?, ?, ?)`,
      [
        `📉 Merma registrada en lote ${lote.codigo_lote}: ${cantidad} jabas. Motivo: ${motivo || 'No especificado'}`,
        id,
        req.user.userId
      ]
    );

    await connection.commit();

    res.json({
      message: 'Merma registrada exitosamente',
      lote: { ...lote, cantidad_actual: lote.cantidad_actual - cantidad, mermas: lote.mermas + cantidad }
    });

  } catch (error) {
    await connection.rollback();
    console.error('Error en registrarMerma:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo registrar la merma' 
    });
  } finally {
    connection.release();
  }
};

module.exports = {
  getLotes,
  createLote,
  registrarMerma,
};
