const express = require('express');
const router = express.Router();
const { authenticateToken } = require('../middleware/auth');
const { getVentasPorPeriodo } = require('../controllers/reporteController');

// Todas las rutas requieren autenticación
router.use(authenticateToken);

/**
 * GET /api/reportes/ventas-periodo
 * Obtener estadísticas de ventas por período con comparación
 * Query params: periodo = 'hoy' | 'semana' | 'mes'
 */
router.get('/ventas-periodo', getVentasPorPeriodo);

module.exports = router;
