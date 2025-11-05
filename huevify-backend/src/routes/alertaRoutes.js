const express = require('express');
const { getAlertas, marcarAtendida, crearAlerta, verificarYCrearAlertas } = require('../controllers/alertaController');
const { authenticateToken } = require('../middleware/auth');

const router = express.Router();

// Todas las rutas requieren autenticación
router.use(authenticateToken);

// Rutas específicas primero (antes de las genéricas)
router.get('/pendientes', (req, res) => {
  // Forzar el parámetro atendida=false para obtener solo pendientes
  req.query.atendida = 'false';
  return getAlertas(req, res);
});

// Verificar y crear alertas automáticas
router.post('/verificar', verificarYCrearAlertas);

router.get('/', getAlertas);
router.put('/:id/atender', marcarAtendida);
router.post('/', crearAlerta);

module.exports = router;
