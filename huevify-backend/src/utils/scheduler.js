const { pool } = require('../config/database');

/**
 * Verificación automática de alertas de caducidad
 * Se ejecuta periódicamente para mantener alertas actualizadas
 */
async function verificarAlertasCaducidad() {
  try {
    console.log('🔍 [SCHEDULER] Verificando lotes para alertas de caducidad...');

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

    console.log(`📦 [SCHEDULER] Lotes activos encontrados: ${lotes.length}`);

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

      // Solo crear/actualizar alertas para lotes con 14 días o menos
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
          // Si existe, actualizar la prioridad y mensaje si cambió
          if (alertaExistente[0].prioridad !== prioridad) {
            await pool.query(
              `UPDATE alertas 
               SET prioridad = ?, mensaje = ?
               WHERE id = ?`,
              [prioridad, mensaje, alertaExistente[0].id]
            );
            alertasActualizadas++;
            console.log(`🔄 [SCHEDULER] Alerta actualizada: ${lote.codigo_lote} → ${prioridad}`);
          }
        } else {
          // Si no existe, crear nueva alerta
          await pool.query(
            `INSERT INTO alertas (tipo, prioridad, mensaje, lote_id, usuario_id)
             VALUES ('caducidad', ?, ?, ?, 1)`,
            [prioridad, mensaje, lote.id]
          );
          alertasCreadas++;
          console.log(`✅ [SCHEDULER] Alerta creada: ${lote.codigo_lote} → ${prioridad} (${diasRestantes} días)`);
        }
      }
    }

    console.log(`🎉 [SCHEDULER] Completado: ${alertasCreadas} creadas, ${alertasActualizadas} actualizadas`);

    return {
      lotesRevisados: lotes.length,
      alertasCreadas,
      alertasActualizadas
    };

  } catch (error) {
    console.error('❌ [SCHEDULER] Error en verificación automática:', error);
    throw error;
  }
}

/**
 * Inicia el scheduler para verificaciones automáticas
 * Se ejecuta cada 6 horas
 */
function iniciarScheduler() {
  console.log('⏰ Iniciando scheduler de alertas automáticas...');
  
  // Ejecutar inmediatamente al iniciar
  verificarAlertasCaducidad()
    .then(resultado => {
      console.log('✅ Verificación inicial completada:', resultado);
    })
    .catch(error => {
      console.error('❌ Error en verificación inicial:', error);
    });

  // Ejecutar cada 6 horas (21,600,000 ms)
  const SEIS_HORAS = 6 * 60 * 60 * 1000;
  setInterval(() => {
    verificarAlertasCaducidad()
      .then(resultado => {
        console.log('✅ Verificación programada completada:', resultado);
      })
      .catch(error => {
        console.error('❌ Error en verificación programada:', error);
      });
  }, SEIS_HORAS);

  console.log('✅ Scheduler iniciado - verificación cada 6 horas');
}

module.exports = {
  verificarAlertasCaducidad,
  iniciarScheduler
};
