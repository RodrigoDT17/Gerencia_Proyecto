const jwt = require('jsonwebtoken');

// Middleware para verificar JWT
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ 
      error: 'Token no proporcionado',
      message: 'Acceso denegado' 
    });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded; // { userId, email, rol }
    next();
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ 
        error: 'Token expirado',
        message: 'Por favor, inicia sesión nuevamente' 
      });
    }
    return res.status(403).json({ 
      error: 'Token inválido',
      message: 'Acceso denegado' 
    });
  }
};

// Middleware para verificar rol de administrador
const requireAdmin = (req, res, next) => {
  if (req.user.rol !== 'admin') {
    return res.status(403).json({ 
      error: 'Acceso restringido',
      message: 'Se requieren privilegios de administrador' 
    });
  }
  next();
};

module.exports = {
  authenticateToken,
  requireAdmin,
};
