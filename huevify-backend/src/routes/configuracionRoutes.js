const express = require('express');
const router = express.Router();
const configuracionController = require('../controllers/configuracionController');
const { authenticateToken } = require('../middleware/auth');

// Todas las rutas requieren autenticación
router.use(authenticateToken);

// GET /api/configuracion
router.get('/', configuracionController.getConfiguracion);

// POST /api/configuracion
router.post('/', configuracionController.updateConfiguracion);

// PUT /api/configuracion/:id
router.put('/:id', configuracionController.updateConfiguracionById);

module.exports = router;
