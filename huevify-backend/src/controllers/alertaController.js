const { pool } = require('../config/database');

// GET /api/alertas
const getAlertas = async (req, res) => {
  try {
    const { prioridad, atendida } = req.query;
    
    console.log('📢 GET /api/alertas - Query params:', { prioridad, atendida });

    let query = `
      SELECT 
        a.*,
        l.codigo_lote,
        u.nombre as usuario_nombre
      FROM alertas a
      LEFT JOIN lotes l ON a.lote_id = l.id
      LEFT JOIN usuarios u ON a.usuario_id = u.id
      WHERE 1=1
    `;

    const params = [];

    // Filtro por prioridad
    if (prioridad && ['alta', 'media', 'baja'].includes(prioridad)) {
      query += ` AND a.prioridad = ?`;
      params.push(prioridad);
    }

    // Filtro por estado (atendida/pendiente)
    if (atendida !== undefined) {
      const isAtendida = atendida === 'true' || atendida === true;
      query += ` AND a.atendida = ?`;
      params.push(isAtendida ? 1 : 0);
      console.log(`🔍 Filtrando alertas atendidas: ${isAtendida}`);
    }

    query += ` ORDER BY 
      CASE a.prioridad 
        WHEN 'alta' THEN 1
        WHEN 'media' THEN 2
        WHEN 'baja' THEN 3
      END,
      a.fecha_creacion DESC
    `;

    const [rows] = await pool.query(query, params);
    
    console.log(`✅ Alertas encontradas: ${rows.length}`);

    res.json({
      alertas: rows,
      total: rows.length
    });

  } catch (error) {
    console.error('Error en getAlertas:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudieron obtener las alertas' 
    });
  }
};

// PUT /api/alertas/:id/atender
const marcarAtendida = async (req, res) => {
  try {
    const { id } = req.params;

    // Verificar que la alerta existe
    const [alertaCheck] = await pool.query(
      'SELECT * FROM alertas WHERE id = ?',
      [id]
    );

    if (alertaCheck.length === 0) {
      return res.status(404).json({ 
        error: 'Alerta no encontrada',
        message: 'La alerta especificada no existe' 
      });
    }

    // Marcar como atendida
    console.log(`📝 Marcando alerta ${id} como atendida...`);
    const [result] = await pool.query(
      `UPDATE alertas 
       SET atendida = 1,
           fecha_atencion = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [id]
    );
    console.log(`✅ Alerta ${id} marcada como atendida. Rows affected: ${result.affectedRows}`);

    // Obtener la alerta actualizada
    const [updatedAlerta] = await pool.query(
      'SELECT * FROM alertas WHERE id = ?',
      [id]
    );

    res.json({
      message: 'Alerta marcada como atendida',
      alerta: updatedAlerta[0]
    });

  } catch (error) {
    console.error('Error en marcarAtendida:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo actualizar la alerta' 
    });
  }
};

// POST /api/alertas (crear alerta manualmente - opcional)
const crearAlerta = async (req, res) => {
  try {
    const { tipo, prioridad, mensaje, loteId } = req.body;

    if (!tipo || !prioridad || !mensaje) {
      return res.status(400).json({ 
        error: 'Campos incompletos',
        message: 'Tipo, prioridad y mensaje son requeridos' 
      });
    }

    if (!['caducidad', 'stock_minimo', 'sistema'].includes(tipo)) {
      return res.status(400).json({ 
        error: 'Tipo inválido',
        message: 'El tipo debe ser: caducidad, stock_minimo o sistema' 
      });
    }

    if (!['alta', 'media', 'baja'].includes(prioridad)) {
      return res.status(400).json({ 
        error: 'Prioridad inválida',
        message: 'La prioridad debe ser: alta, media o baja' 
      });
    }

    const [result] = await pool.query(
      `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
       VALUES (?, ?, ?, ?, ?)`,
      [tipo, prioridad, mensaje, loteId || null, req.user.userId]
    );

    // Obtener la alerta creada
    const [newAlerta] = await pool.query(
      'SELECT * FROM alertas WHERE id = ?',
      [result.insertId]
    );

    res.status(201).json({
      message: 'Alerta creada exitosamente',
      alerta: newAlerta[0]
    });

  } catch (error) {
    console.error('Error en crearAlerta:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo crear la alerta' 
    });
  }
};

// POST /api/alertas/verificar - Verificar y crear alertas automáticas de caducidad
const verificarYCrearAlertas = async (req, res) => {
  try {
    console.log('🔍 Verificando lotes para generar alertas automáticas...');

    // Obtener todos los lotes con stock disponible
    const [lotes] = await pool.query(`
      SELECT 
        l.*,
        DATEDIFF(l.fecha_caducidad, CURDATE()) as dias_restantes
      FROM lotes l
      WHERE l.cantidad_actual > 0
        AND l.fecha_caducidad >= CURDATE()
      ORDER BY l.fecha_caducidad ASC
    `);

    console.log(`📦 Lotes activos encontrados: ${lotes.length}`);

    let alertasCreadas = 0;
    let alertasActualizadas = 0;

    for (const lote of lotes) {
      const diasRestantes = lote.dias_restantes;
      
      // Determinar prioridad según días restantes
      let prioridad = 'baja';
      if (diasRestantes <= 7) {
        prioridad = 'alta';
      } else if (diasRestantes <= 14) {
        prioridad = 'media';
      }

      // Solo crear alertas para lotes con 14 días o menos
      if (diasRestantes <= 14) {
        // Verificar si ya existe una alerta de caducidad pendiente para este lote
        const [alertaExistente] = await pool.query(
          `SELECT id, prioridad FROM alertas 
           WHERE lote_id = ? 
             AND tipo = 'caducidad' 
             AND atendida = 0
           LIMIT 1`,
          [lote.id]
        );

        const mensaje = diasRestantes === 0 
          ? `⚠️ ¡URGENTE! El lote ${lote.codigo_lote} caduca HOY`
          : diasRestantes === 1
            ? `⚠️ El lote ${lote.codigo_lote} caduca MAÑANA`
            : `⏰ El lote ${lote.codigo_lote} caduca en ${diasRestantes} días`;

        if (alertaExistente.length > 0) {
          // Si existe, actualizar la prioridad si cambió
          if (alertaExistente[0].prioridad !== prioridad) {
            await pool.query(
              `UPDATE alertas 
               SET prioridad = ?, mensaje = ?
               WHERE id = ?`,
              [prioridad, mensaje, alertaExistente[0].id]
            );
            alertasActualizadas++;
            console.log(`🔄 Alerta actualizada para lote ${lote.codigo_lote}: ${prioridad}`);
          }
        } else {
          // Si no existe, crear nueva alerta
          await pool.query(
            `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
             VALUES ('caducidad', ?, ?, ?, 1)`,
            [prioridad, mensaje, lote.id]
          );
          alertasCreadas++;
          console.log(`✅ Alerta creada para lote ${lote.codigo_lote}: ${prioridad} (${diasRestantes} días)`);
        }
      }
    }

    console.log(`🎉 Verificación completada: ${alertasCreadas} creadas, ${alertasActualizadas} actualizadas`);

    res.json({
      message: 'Verificación de alertas completada',
      lotesRevisados: lotes.length,
      alertasCreadas,
      alertasActualizadas,
      total: alertasCreadas + alertasActualizadas
    });

  } catch (error) {
    console.error('Error en verificarYCrearAlertas:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudieron verificar las alertas' 
    });
  }
};

module.exports = {
  getAlertas,
  marcarAtendida,
  crearAlerta,
  verificarYCrearAlertas,
};
