const express = require('express');
const { getVentasDiarias, registrarVenta } = require('../controllers/ventaController');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas las rutas requieren autenticación
router.use(authenticateToken);

router.get('/diarias', getVentasDiarias);
router.post('/', registrarVenta);

module.exports = router;
