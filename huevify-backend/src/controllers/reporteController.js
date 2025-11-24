const { pool } = require('../config/database');

/**
 * GET /api/reportes/ventas-periodo
 * Retorna estadísticas de ventas por período (día, semana, mes)
 */
const getVentasPorPeriodo = async (req, res) => {
  try {
    const { periodo = 'hoy' } = req.query; // 'hoy', 'semana', 'mes'
    
    console.log('📊 Solicitando reporte de ventas - Período:', periodo);

    let fechaInicio, fechaFin, fechaInicioPrevio, fechaFinPrevio;
    const hoy = new Date();
    
    // Calcular rangos de fechas según el período
    switch (periodo) {
      case 'semana':
        // Última semana (7 días)
        fechaFin = new Date(hoy);
        fechaInicio = new Date(hoy);
        fechaInicio.setDate(fechaInicio.getDate() - 6);
        
        // Semana anterior (para comparación)
        fechaFinPrevio = new Date(fechaInicio);
        fechaFinPrevio.setDate(fechaFinPrevio.getDate() - 1);
        fechaInicioPrevio = new Date(fechaFinPrevio);
        fechaInicioPrevio.setDate(fechaInicioPrevio.getDate() - 6);
        break;
        
      case 'mes':
        // Último mes (30 días)
        fechaFin = new Date(hoy);
        fechaInicio = new Date(hoy);
        fechaInicio.setDate(fechaInicio.getDate() - 29);
        
        // Mes anterior (para comparación)
        fechaFinPrevio = new Date(fechaInicio);
        fechaFinPrevio.setDate(fechaFinPrevio.getDate() - 1);
        fechaInicioPrevio = new Date(fechaFinPrevio);
        fechaInicioPrevio.setDate(fechaInicioPrevio.getDate() - 29);
        break;
        
      case 'hoy':
      default:
        // Hoy
        fechaInicio = new Date(hoy);
        fechaFin = new Date(hoy);
        
        // Ayer (para comparación)
        fechaInicioPrevio = new Date(hoy);
        fechaInicioPrevio.setDate(fechaInicioPrevio.getDate() - 1);
        fechaFinPrevio = new Date(fechaInicioPrevio);
        break;
    }

    // Formatear fechas para MySQL
    const formatearFecha = (fecha) => fecha.toISOString().split('T')[0];
    
    const fechaInicioStr = formatearFecha(fechaInicio);
    const fechaFinStr = formatearFecha(fechaFin);
    const fechaInicioPrevioStr = formatearFecha(fechaInicioPrevio);
    const fechaFinPrevioStr = formatearFecha(fechaFinPrevio);

    console.log('📅 Período actual:', fechaInicioStr, 'a', fechaFinStr);
    console.log('📅 Período previo:', fechaInicioPrevioStr, 'a', fechaFinPrevioStr);

    // Consultar estadísticas del período actual
    const [estadisticasActuales] = await pool.query(
      `SELECT 
        COUNT(*) as total_ventas,
        COALESCE(SUM(cantidad_jabas), 0) as total_jabas,
        COALESCE(SUM(precio_total), 0) as total_ingresos,
        COALESCE(AVG(precio_unitario), 0) as precio_promedio
       FROM ventas
       WHERE fecha BETWEEN ? AND ?`,
      [fechaInicioStr, fechaFinStr]
    );

    // Consultar estadísticas del período previo
    const [estadisticasPrevias] = await pool.query(
      `SELECT 
        COUNT(*) as total_ventas,
        COALESCE(SUM(cantidad_jabas), 0) as total_jabas,
        COALESCE(SUM(precio_total), 0) as total_ingresos
       FROM ventas
       WHERE fecha BETWEEN ? AND ?`,
      [fechaInicioPrevioStr, fechaFinPrevioStr]
    );

    // Consultar ventas diarias (para gráfico)
    const [ventasDiarias] = await pool.query(
      `SELECT 
        fecha,
        COUNT(*) as num_ventas,
        COALESCE(SUM(cantidad_jabas), 0) as total_jabas,
        COALESCE(SUM(precio_total), 0) as total_ingresos
       FROM ventas
       WHERE fecha BETWEEN ? AND ?
       GROUP BY fecha
       ORDER BY fecha ASC`,
      [fechaInicioStr, fechaFinStr]
    );

    console.log('📊 Ventas diarias encontradas:', ventasDiarias.length);

    // Calcular porcentajes de cambio
    const calcularCambio = (actual, previo) => {
      if (previo === 0) return actual > 0 ? 100 : 0;
      return ((actual - previo) / previo) * 100;
    };

    const actual = estadisticasActuales[0];
    const previo = estadisticasPrevias[0];

    const cambioVentas = calcularCambio(actual.total_ventas, previo.total_ventas);
    const cambioJabas = calcularCambio(actual.total_jabas, previo.total_jabas);
    const cambioIngresos = calcularCambio(actual.total_ingresos, previo.total_ingresos);

    console.log('📈 Cambios calculados:', {
      ventas: `${cambioVentas.toFixed(1)}%`,
      jabas: `${cambioJabas.toFixed(1)}%`,
      ingresos: `${cambioIngresos.toFixed(1)}%`
    });

    res.json({
      periodo,
      fecha_inicio: fechaInicioStr,
      fecha_fin: fechaFinStr,
      estadisticas_actuales: {
        total_ventas: parseInt(actual.total_ventas),
        total_jabas: parseInt(actual.total_jabas),
        total_ingresos: parseFloat(actual.total_ingresos),
        precio_promedio: parseFloat(actual.precio_promedio)
      },
      estadisticas_previas: {
        total_ventas: parseInt(previo.total_ventas),
        total_jabas: parseInt(previo.total_jabas),
        total_ingresos: parseFloat(previo.total_ingresos)
      },
      comparacion: {
        cambio_ventas: parseFloat(cambioVentas.toFixed(1)),
        cambio_jabas: parseFloat(cambioJabas.toFixed(1)),
        cambio_ingresos: parseFloat(cambioIngresos.toFixed(1))
      },
      ventas_diarias: ventasDiarias.map(v => ({
        fecha: v.fecha,
        num_ventas: parseInt(v.num_ventas),
        total_jabas: parseInt(v.total_jabas),
        total_ingresos: parseFloat(v.total_ingresos)
      }))
    });

  } catch (error) {
    console.error('❌ Error en getVentasPorPeriodo:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudieron obtener las estadísticas' 
    });
  }
};

module.exports = {
  getVentasPorPeriodo
};
