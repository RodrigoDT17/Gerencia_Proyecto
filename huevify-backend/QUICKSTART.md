# 🚀 Guía Rápida - Huevify Backend

## ⚡ Instalación Rápida

### 1. Instalar dependencias
```bash
npm install
```

### 2. Configurar PostgreSQL

Asegúrate de tener PostgreSQL instalado y corriendo. Luego crea la base de datos:

```bash
# En psql o pgAdmin
CREATE DATABASE huevify_db;
```

### 3. Configurar variables de entorno

El archivo `.env` ya está creado con valores por defecto. **IMPORTANTE:** Actualiza `DB_PASSWORD` con tu contraseña de PostgreSQL:

```env
DB_PASSWORD=tu_password_de_postgres
```

### 4. Inicializar base de datos y datos de prueba

```bash
# Crea las tablas
npm run init-db

# Inserta datos de prueba
npm run seed

# O ejecuta ambos con un solo comando:
npm run setup
```

### 5. Iniciar el servidor

```bash
# Modo desarrollo (con auto-reload)
npm run dev

# Modo producción
npm start
```

El servidor estará disponible en: **http://localhost:3000**

---

## 🧪 Probar la API

### Usuarios de prueba creados por el seed:

| Email | Contraseña | Rol |
|-------|------------|-----|
| admin@huevify.com | admin123 | admin |
| vendedor@huevify.com | vendedor123 | vendedor |

### Ejemplo de login con cURL:

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@huevify.com",
    "password": "admin123"
  }'
```

**Respuesta:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "email": "admin@huevify.com",
    "nombre": "Administrador",
    "rol": "admin"
  }
}
```

### Usar el token en peticiones protegidas:

```bash
# Guarda el token
TOKEN="tu_token_aqui"

# Obtener lotes
curl http://localhost:3000/api/lotes \
  -H "Authorization: Bearer $TOKEN"

# Obtener perfil del usuario
curl http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer $TOKEN"
```

---

## 📊 Datos de ejemplo incluidos

El script `seed` crea:

- ✅ **2 usuarios** (admin y vendedor)
- ✅ **4 lotes** con diferentes estados y fechas de caducidad
- ✅ **5 ventas** (mayoristas y minoristas)
- ✅ **4 alertas** (caducidad, stock mínimo, sistema)

---

## 🐛 Solución de problemas

### Error: "no se pudo conectar a PostgreSQL"
1. Verifica que PostgreSQL esté corriendo: `pg_ctl status` o revisa los servicios de Windows
2. Verifica las credenciales en `.env`
3. Asegúrate que la base de datos `huevify_db` exista

### Error: "relation does not exist"
Las tablas no están creadas. Ejecuta:
```bash
npm run init-db
```

### Puerto 3000 ocupado
Cambia el puerto en `.env`:
```env
PORT=3001
```

---

## 📚 Endpoints principales

Ver `README.md` para documentación completa de todos los endpoints.

**Principales:**

- `POST /api/auth/login` - Iniciar sesión
- `GET /api/lotes` - Listar lotes (FIFO)
- `POST /api/lotes` - Crear nuevo lote
- `POST /api/ventas` - Registrar venta
- `GET /api/alertas` - Obtener alertas

---

## 🔄 Comandos útiles

```bash
# Desarrollo con auto-reload
npm run dev

# Reiniciar base de datos (CUIDADO: borra todos los datos)
npm run init-db && npm run seed

# Ver logs en tiempo real (si usas PM2)
pm2 logs huevify-api

# Detener servidor
Ctrl + C
```

---

## 📦 Estructura del proyecto

```
huevify-backend/
├── src/
│   ├── config/         # Configuración (DB, init, seed)
│   ├── controllers/    # Lógica de negocio
│   ├── routes/         # Definición de rutas
│   ├── middleware/     # Autenticación JWT
│   ├── app.js         # Configuración Express
│   └── server.js      # Punto de entrada
├── .env               # Variables de entorno
├── package.json       # Dependencias
└── README.md          # Documentación completa
```

---

## ✅ Checklist de instalación

- [ ] PostgreSQL instalado y corriendo
- [ ] Base de datos `huevify_db` creada
- [ ] `npm install` ejecutado
- [ ] `.env` configurado con DB_PASSWORD correcta
- [ ] `npm run init-db` ejecutado sin errores
- [ ] `npm run seed` ejecutado sin errores
- [ ] `npm run dev` inicia el servidor en puerto 3000
- [ ] Login funciona con usuarios de prueba

---

**¡Listo! Tu backend Huevify está funcionando** 🎉

Para integrar con Flutter, actualiza la URL en `lib/core/api/api_service.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
// O usa tu IP local si pruebas en dispositivo físico:
// static const String baseUrl = 'http://192.168.1.X:3000/api';
```
