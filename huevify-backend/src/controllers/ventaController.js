const { pool } = require('../config/database');

// GET /api/ventas/diarias
const getVentasDiarias = async (req, res) => {
  try {
    const { fecha } = req.query; // formato: YYYY-MM-DD
    const fechaConsulta = fecha || new Date().toISOString().split('T')[0];

    console.log('🔍 Fecha de consulta:', fechaConsulta);

    // Ventas del día
    const [ventasResult] = await pool.query(
      `SELECT 
        v.*,
        l.codigo_lote,
        u.nombre as vendedor
       FROM ventas v
       LEFT JOIN lotes l ON v.lote_id = l.id
       LEFT JOIN usuarios u ON v.usuario_id = u.id
       WHERE v.fecha = ?
       ORDER BY v.hora DESC`,
      [fechaConsulta]
    );

    console.log('📊 Ventas encontradas:', ventasResult.length);

    // Resumen del día
    const [resumenResult] = await pool.query(
      `SELECT 
        COUNT(*) as total_ventas,
        SUM(cantidad_jabas) as total_jabas,
        SUM(precio_total) as total_ingresos,
        SUM(CASE WHEN tipo_venta = 'mayorista' THEN precio_total ELSE 0 END) as ingresos_mayorista,
        SUM(CASE WHEN tipo_venta = 'minorista' THEN precio_total ELSE 0 END) as ingresos_minorista
       FROM ventas
       WHERE fecha = ?`,
      [fechaConsulta]
    );

    console.log('📈 Resumen BD:', {
      total_ventas: resumenResult[0].total_ventas,
      total_jabas: resumenResult[0].total_jabas,
      total_ingresos: resumenResult[0].total_ingresos
    });

    // Formatear ventas con números en lugar de strings
    const ventasFormateadas = ventasResult.map(venta => ({
      ...venta,
      cantidad_jabas: venta.cantidad_jabas ? parseInt(venta.cantidad_jabas) : 0,
      precio_unitario: venta.precio_unitario ? parseFloat(venta.precio_unitario) : 0,
      precio_total: venta.precio_total ? parseFloat(venta.precio_total) : 0,
      // Convertir fecha a string ISO para Flutter
      fecha: venta.fecha ? new Date(venta.fecha).toISOString().split('T')[0] : null,
    }));

    console.log('📋 Ventas formateadas a enviar:', ventasFormateadas.map(v => ({
      id: v.id,
      cantidad: v.cantidad_jabas,
      total: v.precio_total,
      cliente: v.cliente
    })));

    // Formatear resumen con números
    const resumenFormateado = {
      total_ventas: resumenResult[0].total_ventas ? parseInt(resumenResult[0].total_ventas) : 0,
      total_jabas: resumenResult[0].total_jabas ? parseInt(resumenResult[0].total_jabas) : 0,
      total_ingresos: resumenResult[0].total_ingresos ? parseFloat(resumenResult[0].total_ingresos) : 0,
      ingresos_mayorista: resumenResult[0].ingresos_mayorista ? parseFloat(resumenResult[0].ingresos_mayorista) : 0,
      ingresos_minorista: resumenResult[0].ingresos_minorista ? parseFloat(resumenResult[0].ingresos_minorista) : 0,
    };

    res.json({
      fecha: fechaConsulta,
      ventas: ventasFormateadas,
      resumen: resumenFormateado
    });

  } catch (error) {
    console.error('Error en getVentasDiarias:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudieron obtener las ventas' 
    });
  }
};

// POST /api/ventas
const registrarVenta = async (req, res) => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();

    console.log('📦 Body de venta recibido:', JSON.stringify(req.body, null, 2));

    // Aceptar tanto camelCase como snake_case
    const tipoVenta = req.body.tipoVenta || req.body.tipo_venta;
    const cantidadJabas = req.body.cantidadJabas || req.body.cantidad_jabas || req.body.cantidad;
    const loteId = req.body.loteId || req.body.lote_id;
    const cliente = req.body.cliente;

    console.log('✅ Datos procesados:', { tipoVenta, cantidadJabas, loteId, cliente });

    // Validaciones
    if (!tipoVenta || !cantidadJabas || !loteId) {
      await connection.rollback();
      console.log('❌ Validación fallida:', { tipoVenta, cantidadJabas, loteId });
      return res.status(400).json({ 
        error: 'Campos incompletos',
        message: 'Tipo de venta, cantidad y lote son requeridos' 
      });
    }

    if (!['mayorista', 'minorista'].includes(tipoVenta)) {
      await connection.rollback();
      return res.status(400).json({ 
        error: 'Tipo inválido',
        message: 'El tipo de venta debe ser mayorista o minorista' 
      });
    }

    if (cantidadJabas <= 0) {
      await connection.rollback();
      return res.status(400).json({ 
        error: 'Cantidad inválida',
        message: 'La cantidad debe ser mayor a 0' 
      });
    }

    // Obtener lote y verificar stock
    const [loteResult] = await connection.query(
      'SELECT * FROM lotes WHERE id = ?',
      [loteId]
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
    if (lote.cantidad_actual < cantidadJabas) {
      await connection.rollback();
      return res.status(400).json({ 
        error: 'Stock insuficiente',
        message: `Solo hay ${lote.cantidad_actual} jabas disponibles en este lote` 
      });
    }

    // Aceptar precio unitario del frontend (si se envía) o usar el del lote como fallback
    let precioUnitario;
    
    if (req.body.precioUnitario || req.body.precio_unitario) {
      // Usar el precio enviado desde el frontend
      precioUnitario = parseFloat(req.body.precioUnitario || req.body.precio_unitario);
      console.log('💰 Usando precio del frontend:', precioUnitario);
    } else {
      // Fallback: usar precio del lote según tipo de venta
      precioUnitario = tipoVenta === 'mayorista' 
        ? parseFloat(lote.precio_venta_mayorista)
        : parseFloat(lote.precio_venta_minorista);
      console.log('💰 Usando precio del lote:', precioUnitario);
    }

    const precioTotal = (precioUnitario * cantidadJabas).toFixed(2);
    
    console.log('📊 Cálculo de venta:', {
      cantidad: cantidadJabas,
      precioUnitario,
      precioTotal
    });

    // Registrar venta
    const [ventaResult] = await connection.query(
      `INSERT INTO ventas (
        fecha, hora, tipo_venta, cantidad_jabas,
        precio_unitario, precio_total, cliente,
        lote_id, usuario_id
      ) VALUES (
        CURDATE(), CURTIME(), ?, ?, ?, ?, ?, ?, ?
      )`,
      [
        tipoVenta,
        cantidadJabas,
        precioUnitario,
        precioTotal,
        cliente || null,
        loteId,
        req.user.userId
      ]
    );

    // Actualizar stock del lote
    await connection.query(
      `UPDATE lotes 
       SET cantidad_actual = cantidad_actual - ?,
           vendidos = vendidos + ?
       WHERE id = ?`,
      [cantidadJabas, cantidadJabas, loteId]
    );

    // Verificar si se generó alerta de stock mínimo
    const nuevoStock = lote.cantidad_actual - cantidadJabas;
    const stockMinimo = lote.stock_minimo;

    if (nuevoStock <= stockMinimo && nuevoStock > 0) {
      await connection.query(
        `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
         VALUES ('stock_minimo', 'media', ?, ?, ?)`,
        [
          `📉 El lote ${lote.codigo_lote} está por debajo del stock mínimo (${nuevoStock}/${stockMinimo} jabas)`,
          loteId,
          req.user.userId
        ]
      );
    }

    await connection.commit();

    // Obtener la venta completa que acabamos de crear
    const [ventaCreada] = await connection.query(
      'SELECT * FROM ventas WHERE id = ?',
      [ventaResult.insertId]
    );

    const ventaCompleta = ventaCreada[0];

    // Formatear con números para Flutter
    const ventaFormateada = {
      id: ventaCompleta.id,
      lote_id: ventaCompleta.lote_id,
      usuario_id: ventaCompleta.usuario_id,
      cantidad_jabas: parseInt(ventaCompleta.cantidad_jabas),
      tipo_venta: ventaCompleta.tipo_venta,
      precio_unitario: parseFloat(ventaCompleta.precio_unitario),
      precio_total: parseFloat(ventaCompleta.precio_total),
      cliente: ventaCompleta.cliente,
      fecha: ventaCompleta.fecha,
      hora: ventaCompleta.hora,
    };

    console.log('✅ Venta registrada exitosamente:', ventaFormateada);

    res.status(201).json(ventaFormateada);

  } catch (error) {
    await connection.rollback();
    console.error('Error en registrarVenta:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo registrar la venta' 
    });
  } finally {
    connection.release();
  }
};

module.exports = {
  getVentasDiarias,
  registrarVenta,
};
