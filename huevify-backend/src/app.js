const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

// Importar rutas
const authRoutes = require('./routes/authRoutes');
const loteRoutes = require('./routes/loteRoutes');
const ventaRoutes = require('./routes/ventaRoutes');
const alertaRoutes = require('./routes/alertaRoutes');
const reporteRoutes = require('./routes/reporteRoutes');
const configuracionRoutes = require('./routes/configuracionRoutes');

const app = express();

// Middlewares de seguridad
app.use(helmet());
app.use(cors({
  origin: process.env.CORS_ORIGIN || '*',
  credentials: true
}));

// Middlewares de parseo
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logger
if (process.env.NODE_ENV !== 'production') {
  app.use(morgan('dev'));
} else {
  app.use(morgan('combined'));
}

// Ruta de health check
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    service: 'Huevify API'
  });
});

// Montar rutas de la API
app.use('/api/auth', authRoutes);
app.use('/api/lotes', loteRoutes);
app.use('/api/ventas', ventaRoutes);
app.use('/api/alertas', alertaRoutes);
app.use('/api/reportes', reporteRoutes);
app.use('/api/configuracion', configuracionRoutes);

// Ruta raíz
app.get('/', (req, res) => {
  res.json({
    message: '🥚 Bienvenido a Huevify API',
    version: '1.0.0',
    endpoints: {
      auth: '/api/auth',
      lotes: '/api/lotes',
      ventas: '/api/ventas',
      alertas: '/api/alertas',
      reportes: '/api/reportes'
    },
    docs: 'Ver README.md para documentación completa'
  });
});

// Manejo de rutas no encontradas
app.use((req, res) => {
  res.status(404).json({
    error: 'Ruta no encontrada',
    message: `No se encontró ${req.method} ${req.path}`,
    availableEndpoints: [
      'POST /api/auth/login',
      'GET /api/auth/me',
      'GET /api/lotes',
      'POST /api/lotes',
      'GET /api/ventas/diarias',
      'POST /api/ventas',
      'GET /api/alertas',
      'PUT /api/alertas/:id/atender'
    ]
  });
});

// Manejador global de errores
app.use((err, req, res, next) => {
  console.error('Error no manejado:', err);

  res.status(err.status || 500).json({
    error: err.message || 'Error interno del servidor',
    message: process.env.NODE_ENV === 'production'
      ? 'Ocurrió un error inesperado'
      : err.stack
  });
});

module.exports = app;
