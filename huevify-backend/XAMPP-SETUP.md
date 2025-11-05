# 🚀 Instalación Rápida con XAMPP

## ✅ Prerrequisitos

- ✅ XAMPP instalado y funcional
- ✅ Node.js instalado (v14 o superior)
- ✅ npm instalado

## 📝 Pasos de Instalación

### 1. Iniciar XAMPP

Abre XAMPP Control Panel y arranca:
- ✅ **Apache** (opcional, solo si usarás phpMyAdmin)
- ✅ **MySQL** (OBLIGATORIO)

### 2. Crear la base de datos

Tienes dos opciones:

**Opción A: Con phpMyAdmin (más fácil)**
1. Abre http://localhost/phpmyadmin
2. Click en "Nueva" (para crear base de datos)
3. Nombre: `huevify_db`
4. Cotejamiento: `utf8mb4_unicode_ci`
5. Click en "Crear"

**Opción B: Con línea de comandos**
```bash
# Abre una terminal en la carpeta de XAMPP (por ejemplo C:\xampp)
mysql\bin\mysql.exe -u root

# Dentro de MySQL, ejecuta:
CREATE DATABASE huevify_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EXIT;
```

### 3. Instalar dependencias del backend

```bash
cd huevify-backend
npm install
```

### 4. Verificar configuración

El archivo `.env` ya está configurado para XAMPP:
```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=huevify_db
DB_USER=root
DB_PASSWORD=
```

**⚠️ IMPORTANTE:** XAMPP por defecto NO tiene contraseña para root, por eso `DB_PASSWORD` está vacío.

### 5. Crear las tablas

```bash
npm run init-db
```

Deberías ver:
```
✅ Tabla usuarios creada
✅ Tabla lotes creada
✅ Tabla ventas creada
✅ Tabla alertas creada
🎉 Base de datos inicializada correctamente
```

### 6. Insertar datos de prueba

```bash
npm run seed
```

Deberías ver:
```
✅ Usuarios creados
✅ Lotes creados
✅ Ventas creadas
✅ Stock de lotes actualizado
✅ Alertas creadas
🎉 Seed completado exitosamente

📊 Resumen de datos:
   👥 Usuarios: 2
   📦 Lotes: 4
   💰 Ventas: 5
   🔔 Alertas: 4
```

### 7. Iniciar el servidor

```bash
npm run dev
```

Deberías ver:
```
✅ Conectado a MySQL
═══════════════════════════════════════
🥚  HUEVIFY API SERVER
═══════════════════════════════════════
🚀 Servidor corriendo en puerto 3000
📍 URL: http://localhost:3000
🌍 Entorno: development
💾 Base de datos: huevify_db
═══════════════════════════════════════
```

## ✅ Verificar que funciona

### Opción 1: Navegador
Abre http://localhost:3000 - Deberías ver el mensaje de bienvenida.

### Opción 2: cURL
```bash
curl http://localhost:3000/health
```

### Opción 3: Probar login
```bash
curl -X POST http://localhost:3000/api/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"admin@huevify.com\",\"password\":\"admin123\"}"
```

Respuesta esperada:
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

## 👥 Usuarios de Prueba

| Email | Contraseña | Rol |
|-------|------------|-----|
| admin@huevify.com | admin123 | admin |
| vendedor@huevify.com | vendedor123 | vendedor |

## 🔍 Verificar en phpMyAdmin

1. Abre http://localhost/phpmyadmin
2. Selecciona la base de datos `huevify_db` en el panel izquierdo
3. Deberías ver 4 tablas:
   - usuarios (2 registros)
   - lotes (4 registros)
   - ventas (5 registros)
   - alertas (4 registros)

## 🐛 Solución de Problemas

### Error: "Cannot connect to MySQL"
- ✅ Verifica que MySQL esté corriendo en XAMPP Control Panel
- ✅ Revisa que el puerto sea 3306 (por defecto en XAMPP)
- ✅ Si cambiaste la contraseña de root en XAMPP, actualiza `DB_PASSWORD` en `.env`

### Error: "Unknown database 'huevify_db'"
- Necesitas crear la base de datos primero (ver paso 2)

### Error: "Table doesn't exist"
- Ejecuta: `npm run init-db`

### Error: "Cannot find module 'mysql2'"
- Ejecuta: `npm install`

### Puerto 3000 ocupado
- Cambia el puerto en `.env`: `PORT=3001`
- Reinicia el servidor

### MySQL no inicia en XAMPP
- Puede que el puerto 3306 esté ocupado
- En XAMPP Config de MySQL → my.ini → Cambiar `port=3306` a otro puerto
- Actualiza `DB_PORT` en `.env`

## 🔄 Comandos Útiles

```bash
# Reiniciar todo desde cero
npm run init-db && npm run seed

# Solo crear tablas
npm run init-db

# Solo insertar datos
npm run seed

# Iniciar en modo desarrollo (auto-reload)
npm run dev

# Iniciar en modo producción
npm start

# Ver todas las tablas en MySQL
mysql\bin\mysql.exe -u root -e "USE huevify_db; SHOW TABLES;"
```

## 📱 Integrar con Flutter

Actualiza `lib/core/api/api_service.dart`:

```dart
class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  
  // Si pruebas en emulador Android:
  // static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  // Si pruebas en dispositivo físico (usar tu IP local):
  // static const String baseUrl = 'http://192.168.1.X:3000/api';
}
```

## ✅ Checklist

- [ ] XAMPP instalado
- [ ] MySQL corriendo en XAMPP
- [ ] Base de datos `huevify_db` creada
- [ ] `npm install` ejecutado
- [ ] `npm run init-db` ejecutado sin errores
- [ ] `npm run seed` ejecutado sin errores  
- [ ] `npm run dev` inicia correctamente
- [ ] Login funciona (prueba con cURL o navegador)
- [ ] Puedes ver los datos en phpMyAdmin

## 🎉 ¡Listo!

Tu backend Huevify está funcionando con XAMPP. Ahora puedes:

1. Probar todos los endpoints con Postman o cURL
2. Integrar con tu app Flutter
3. Empezar a desarrollar nuevas funcionalidades

---

**Siguiente paso:** Actualiza la URL del backend en tu app Flutter y prueba el login desde la aplicación móvil.
