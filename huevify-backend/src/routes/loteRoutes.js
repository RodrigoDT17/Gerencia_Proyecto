const express = require('express');
const { getLotes, createLote, registrarMerma } = require('../controllers/loteController');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas las rutas requieren autenticación
router.use(authenticateToken);

router.get('/', getLotes);
router.post('/', createLote);
router.post('/:id/merma', registrarMerma);

module.exports = router;
