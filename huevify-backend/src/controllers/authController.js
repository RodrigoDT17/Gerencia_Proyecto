const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../config/database');

// POST /api/auth/login
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validar campos
    if (!email || !password) {
      return res.status(400).json({ 
        error: 'Campos incompletos',
        message: 'Email y contraseña son requeridos' 
      });
    }

    // Buscar usuario
    const [rows] = await pool.query(
      'SELECT id, email, password_hash, nombre, rol, activo FROM usuarios WHERE email = ?',
      [email]
    );

    if (rows.length === 0) {
      return res.status(401).json({ 
        error: 'Credenciales inválidas',
        message: 'Email o contraseña incorrectos' 
      });
    }

    const usuario = rows[0];

    // Verificar si usuario está activo
    if (!usuario.activo) {
      return res.status(403).json({ 
        error: 'Usuario inactivo',
        message: 'Tu cuenta ha sido desactivada' 
      });
    }

    // Verificar contraseña
    const passwordMatch = await bcrypt.compare(password, usuario.password_hash);
    if (!passwordMatch) {
      return res.status(401).json({ 
        error: 'Credenciales inválidas',
        message: 'Email o contraseña incorrectos' 
      });
    }

    // Generar token JWT
    const token = jwt.sign(
      { 
        userId: usuario.id, 
        email: usuario.email, 
        rol: usuario.rol 
      },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
    );

    // Respuesta exitosa
    res.json({
      token,
      user: {
        id: usuario.id,
        email: usuario.email,
        nombre: usuario.nombre,
        rol: usuario.rol,
      }
    });

  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'Ocurrió un error al iniciar sesión' 
    });
  }
};

// GET /api/auth/me
const getMe = async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, email, nombre, rol, created_at FROM usuarios WHERE id = ?',
      [req.user.userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ 
        error: 'Usuario no encontrado',
        message: 'El usuario no existe' 
      });
    }

    res.json(rows[0]);

  } catch (error) {
    console.error('Error en getMe:', error);
    res.status(500).json({ 
      error: 'Error del servidor',
      message: 'No se pudo obtener la información del usuario' 
    });
  }
};

// POST /api/auth/logout
const logout = async (req, res) => {
  // En JWT stateless, el logout se maneja en el cliente eliminando el token
  // Aquí podríamos agregar el token a una blacklist en Redis si fuera necesario
  res.json({ 
    message: 'Sesión cerrada exitosamente',
    success: true 
  });
};

module.exports = {
  login,
  getMe,
  logout,
};
