# Huevify Backend

Backend REST API para el sistema de gestión de comercialización de huevos.

## 🚀 Tecnologías

- **Node.js** v18+
- **Express** - Framework web
- **PostgreSQL** - Base de datos
- **JWT** - Autenticación
- **bcryptjs** - Hash de contraseñas

## 📦 Instalación

### 1. Instalar dependencias
```bash
npm install
```

### 2. Configurar variables de entorno
Crear archivo `.env` en la raíz:

```env
# Server
PORT=3000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=huevify_db
DB_USER=postgres
DB_PASSWORD=tu_password

# JWT
JWT_SECRET=tu_clave_secreta_super_segura_cambiar_en_produccion
JWT_EXPIRES_IN=24h

# App
STOCK_MINIMO_DEFAULT=100
DIAS_ALERTA_CADUCIDAD=7
```

### 3. Crear base de datos en PostgreSQL

**Opción A: Con psql**
```bash
psql -U postgres
CREATE DATABASE huevify_db;
\q
```

**Opción B: Con pgAdmin**
1. Abrir pgAdmin
2. Click derecho en "Databases" > Create > Database
3. Nombre: `huevify_db`
4. Save

### 4. Inicializar tablas
```bash
npm run init-db
```

### 5. (Opcional) Cargar datos de prueba
```bash
npm run seed
```

### 6. Iniciar servidor
```bash
# Modo desarrollo (con auto-reload)
npm run dev

# Modo producción
npm start
```

El servidor estará corriendo en: **http://localhost:3000**

## 📚 Endpoints

### Autenticación

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "admin@huevify.com",
  "password": "admin123"
}

Response:
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": 1,
    "email": "admin@huevify.com",
    "nombreCompleto": "Administrador",
    "rol": "admin"
  }
}
```

#### Obtener usuario actual
```http
GET /api/auth/me
Authorization: Bearer {token}

Response:
{
  "success": true,
  "user": { ... }
}
```

#### Logout
```http
POST /api/auth/logout
Authorization: Bearer {token}

Response:
{
  "success": true,
  "message": "Sesión cerrada"
}
```

### Lotes

#### Obtener lotes activos
```http
GET /api/lotes
Authorization: Bearer {token}

Response:
{
  "success": true,
  "data": [ ... ]
}
```

#### Crear lote
```http
POST /api/lotes
Authorization: Bearer {token}
Content-Type: application/json

{
  "fechaIngreso": "2025-11-03T10:00:00Z",
  "cantidadInicial": 500,
  "fechaCaducidad": "2025-11-18T23:59:59Z",
  "origen": "Costa",
  "proveedor": "Granja San Juan",
  "precioCompra": 0.40
}
```

#### Registrar merma
```http
POST /api/lotes/:id/merma
Authorization: Bearer {token}
Content-Type: application/json

{
  "cantidad": 20,
  "motivo": "Huevos rotos en transporte"
}
```

### Ventas

#### Obtener ventas diarias
```http
GET /api/ventas/diarias
Authorization: Bearer {token}

Response:
{
  "success": true,
  "data": [ ... ]
}
```

#### Registrar venta
```http
POST /api/ventas
Authorization: Bearer {token}
Content-Type: application/json

{
  "loteId": 1,
  "cantidad": 150,
  "tipoVenta": "mayorista",
  "precioUnitario": 0.50,
  "cliente": "Bodega Central"
}
```

### Alertas

#### Obtener alertas pendientes
```http
GET /api/alertas
Authorization: Bearer {token}

Response:
{
  "success": true,
  "data": [ ... ]
}
```

#### Marcar alerta como atendida
```http
PUT /api/alertas/:id/atender
Authorization: Bearer {token}

Response:
{
  "success": true,
  "message": "Alerta marcada como atendida"
}
```

## 🗄️ Estructura de Base de Datos

### Tabla: usuarios
- id (SERIAL PRIMARY KEY)
- email (VARCHAR UNIQUE)
- password (VARCHAR - hash bcrypt)
- nombre_completo (VARCHAR)
- rol (VARCHAR: 'admin', 'vendedor')
- activo (BOOLEAN)
- fecha_creacion (TIMESTAMP)

### Tabla: lotes
- id (SERIAL PRIMARY KEY)
- fecha_ingreso (TIMESTAMP)
- cantidad_inicial (INTEGER)
- cantidad_actual (INTEGER)
- fecha_caducidad (TIMESTAMP)
- origen (VARCHAR)
- proveedor (VARCHAR)
- lote_proveedor (VARCHAR)
- precio_compra (DECIMAL)
- mermas (INTEGER)
- activo (BOOLEAN)
- fecha_creacion (TIMESTAMP)

### Tabla: ventas
- id (SERIAL PRIMARY KEY)
- lote_id (INTEGER FOREIGN KEY)
- usuario_id (INTEGER FOREIGN KEY)
- cantidad (INTEGER)
- tipo_venta (VARCHAR: 'mayorista', 'minorista')
- precio_unitario (DECIMAL)
- precio_total (DECIMAL)
- cliente (VARCHAR)
- observaciones (TEXT)
- fecha_venta (TIMESTAMP)
- anulada (BOOLEAN)
- motivo_anulacion (TEXT)
- fecha_anulacion (TIMESTAMP)
- fecha_creacion (TIMESTAMP)

### Tabla: alertas
- id (SERIAL PRIMARY KEY)
- tipo (VARCHAR: 'caducidad', 'stock_minimo')
- prioridad (VARCHAR: 'alta', 'media', 'baja')
- mensaje (TEXT)
- lote_id (INTEGER FOREIGN KEY)
- atendida (BOOLEAN)
- fecha_atendida (TIMESTAMP)
- fecha_creacion (TIMESTAMP)

## 👥 Usuarios de Prueba

Después de ejecutar `npm run seed`:

**Admin:**
- Email: `admin@huevify.com`
- Password: `admin123`

**Vendedor:**
- Email: `vendedor@huevify.com`
- Password: `vendedor123`

## 🔒 Seguridad

- ✅ Contraseñas hasheadas con bcrypt (10 rounds)
- ✅ Autenticación JWT
- ✅ Tokens con expiración
- ✅ CORS configurado
- ✅ Helmet para headers de seguridad
- ✅ Validación de inputs
- ✅ SQL injection protection (queries parametrizadas)

## 📁 Estructura del Proyecto

```
huevify-backend/
├── src/
│   ├── config/
│   │   ├── database.js        # Conexión PostgreSQL
│   │   ├── init-db.js         # Script crear tablas
│   │   └── seed.js            # Datos de prueba
│   ├── controllers/
│   │   ├── authController.js
│   │   ├── loteController.js
│   │   ├── ventaController.js
│   │   └── alertaController.js
│   ├── middleware/
│   │   ├── auth.js            # Verificar JWT
│   │   └── errorHandler.js   # Manejo de errores
│   ├── routes/
│   │   ├── authRoutes.js
│   │   ├── loteRoutes.js
│   │   ├── ventaRoutes.js
│   │   └── alertaRoutes.js
│   ├── utils/
│   │   └── helpers.js
│   ├── app.js                 # Configuración Express
│   └── server.js              # Entry point
├── .env                       # Variables de entorno
├── .env.example              # Template de .env
├── .gitignore
├── package.json
└── README.md
```

## 🐛 Troubleshooting

### Error: "Cannot connect to PostgreSQL"
- Verificar que PostgreSQL esté corriendo
- Verificar credenciales en `.env`
- Verificar que la base de datos exista

### Error: "JWT must be provided"
- Asegurarse de enviar el header `Authorization: Bearer {token}`
- Verificar que el token no haya expirado

### Error: "Port 3000 already in use"
- Cambiar el puerto en `.env`
- O matar el proceso: `npx kill-port 3000`

## 📞 Soporte

Para reportar bugs o sugerir mejoras, contactar al equipo de desarrollo.
