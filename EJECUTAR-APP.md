# 🚀 Guía Rápida: Ejecutar Huevify Flutter

## ✅ Cambios Completados

Se han actualizado todos los modelos de datos Flutter para que sean **100% compatibles** con el backend MySQL:

### Archivos Modificados:
1. ✅ `lib/data/models/user_model.dart` - Eliminado `apellido`, `fechaCreacion`, `activo`
2. ✅ `lib/data/models/lote_model.dart` - Mapeado `snake_case` ↔ `camelCase`
3. ✅ `lib/data/models/venta_model.dart` - Mapeado `snake_case` ↔ `camelCase`
4. ✅ `lib/data/models/alerta_model.dart` - Mapeado `snake_case` ↔ `camelCase`
5. ✅ `lib/data/repositories/auth_repository.dart` - Eliminado parámetro `apellido`

---

## 📋 Pasos para Ejecutar

### Paso 1: Verificar Backend ✅

Abrir una terminal y ejecutar:

```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify-backend"
npm start
```

**Salida esperada:**
```
✅ Conectado a MySQL exitosamente
🚀 Servidor corriendo en http://localhost:3000

📋 Endpoints disponibles:
POST   /api/auth/login
POST   /api/auth/logout
GET    /api/auth/me
GET    /api/lotes
POST   /api/lotes
POST   /api/lotes/:id/merma
GET    /api/ventas/diarias
POST   /api/ventas
GET    /api/alertas
```

**Dejar esta terminal abierta** (el backend debe seguir corriendo).

---

### Paso 2: Configurar URL según Dispositivo

#### Opción A: Chrome (Navegador Web) 🌐
**No requiere cambios** - `localhost:3000` funciona directo.

#### Opción B: Emulador Android 📱
Editar `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

#### Opción C: Dispositivo Físico 📲

1. **Obtener IP de tu PC:**
   ```powershell
   ipconfig
   ```
   Buscar "Dirección IPv4" de tu adaptador WiFi/Ethernet.
   Ejemplo: `192.168.1.100`

2. **Actualizar `api_constants.dart`:**
   ```dart
   static const String baseUrl = 'http://192.168.1.100:3000/api';
   ```

3. **Asegurarse de que PC y dispositivo estén en la misma red WiFi.**

---

### Paso 3: Ejecutar Flutter App

Abrir **NUEVA terminal** (dejar la del backend corriendo):

#### Para Chrome:
```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify"
flutter run -d chrome
```

#### Para Emulador Android:
```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify"
flutter run
```

#### Para Dispositivo Físico:
1. Conectar dispositivo por USB
2. Habilitar "Depuración USB" en el dispositivo
3. Ejecutar:
   ```powershell
   cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify"
   flutter devices  # Verificar que aparece tu dispositivo
   flutter run
   ```

---

### Paso 4: Probar Login 🔐

Una vez que la app se abra:

**Credenciales de Administrador:**
- Email: `admin@huevify.com`
- Password: `admin123`

**Credenciales de Vendedor:**
- Email: `vendedor@huevify.com`
- Password: `vendedor123`

**Flujo esperado:**
1. Ingresar credenciales
2. Presionar "Iniciar Sesión"
3. Ver mensaje "Login exitoso"
4. Navegar automáticamente al dashboard

---

## 🐛 Solución de Problemas

### Error: "Connection refused"

**Causa:** Backend no está corriendo o URL incorrecta.

**Solución:**
1. Verificar backend:
   ```powershell
   # En navegador, abrir:
   http://localhost:3000/api/health
   ```
   Debe responder: `{"status": "ok"}`

2. Verificar URL en `api_constants.dart` según dispositivo (ver Paso 2).

### Error: "Failed to bind web development server"

**Causa:** Puerto ocupado por otra aplicación.

**Solución:**
```powershell
# Cerrar todas las ventanas de Chrome
# Cerrar procesos de Flutter:
taskkill /F /IM flutter.exe
taskkill /F /IM dart.exe

# Intentar de nuevo:
flutter run -d chrome
```

### Error: "Invalid JSON" o datos no se muestran

**Causa:** Problema de compatibilidad de modelos.

**Verificación:**
1. Confirmar que los archivos modificados están guardados
2. Hacer "Hot Restart" en Flutter (presionar `R` en la terminal)
3. Si persiste, hacer "Full Restart": Ctrl+C y `flutter run` de nuevo

### Backend devuelve 401 Unauthorized

**Causa:** Token no se está enviando correctamente.

**Verificación:**
1. Hacer logout y volver a hacer login
2. Verificar que las credenciales sean correctas
3. Revisar logs del backend para ver qué está recibiendo

---

## 📊 Datos de Prueba

### Usuarios
| Email | Password | Rol |
|-------|----------|-----|
| admin@huevify.com | admin123 | Administrador |
| vendedor@huevify.com | vendedor123 | Vendedor |

### Lotes (4 en base de datos)
- LOTE-2025-001: 1440 jabas, caduca en 10 días
- LOTE-2025-002: 1800 jabas, caduca en 15 días
- LOTE-2025-003: 200 jabas, caduca en 5 días (⚠️ crítico)
- LOTE-2025-004: 2400 jabas, caduca en 25 días

### Alertas (4 en base de datos)
- 🔴 Alta: Lote 003 próximo a caducar
- 🟡 Media: Lote 003 stock bajo
- 🟡 Media: Lote 001 caduca en 10 días
- 🟢 Baja: Lote 004 registrado (atendida)

---

## ✅ Checklist Final

Antes de empezar:
- [ ] Backend corriendo (`npm start` ejecutado)
- [ ] MySQL con XAMPP iniciado
- [ ] URL correcta en `api_constants.dart` según dispositivo
- [ ] Si es Chrome: navegador cerrado antes de ejecutar
- [ ] Si es Android: emulador iniciado o dispositivo conectado

Durante la prueba:
- [ ] Login exitoso con `admin@huevify.com`
- [ ] Dashboard se muestra correctamente
- [ ] Lista de lotes se carga (4 lotes)
- [ ] Alertas se muestran (4 alertas)
- [ ] Puede registrar una venta
- [ ] Puede marcar una alerta como atendida

---

## 🎯 Qué Esperar

### Vista de Login
- Campos: Email y Password
- Botón: "Iniciar Sesión"
- Mensaje de error si credenciales incorrectas

### Dashboard (después de login)
- **Resumen del día:**
  - Total de ventas
  - Ingresos del día
  - Jabas vendidas
  
- **Accesos rápidos:**
  - Ver lotes
  - Registrar venta
  - Ver alertas
  - Registrar merma

### Vista de Lotes (FIFO)
- Lista ordenada por fecha de caducidad
- Información de cada lote:
  - Código (ej: LOTE-2025-001)
  - Stock actual / inicial
  - Días hasta caducidad
  - Estado (Normal, Atención, Crítico)

### Vista de Alertas
- Filtros: Todas, Pendientes, Atendidas
- Cada alerta muestra:
  - Tipo (caducidad, stock_minimo)
  - Prioridad (Alta, Media, Baja)
  - Mensaje descriptivo
  - Botón "Marcar como atendida"

---

## 📞 Si Algo No Funciona

1. **Verificar logs del backend:**
   - Ver la terminal donde corre `npm start`
   - Buscar errores o requests que llegan

2. **Verificar logs de Flutter:**
   - Ver la terminal donde corre `flutter run`
   - Buscar errores de conexión o parsing

3. **Reinicio completo:**
   ```powershell
   # Detener todo (Ctrl+C en ambas terminales)
   # Cerrar Chrome completamente
   # Reiniciar backend:
   cd huevify-backend
   npm start
   
   # Reiniciar Flutter (nueva terminal):
   cd huevify
   flutter clean
   flutter pub get
   flutter run -d chrome
   ```

---

## 🎉 ¡Listo!

Con estos pasos, tu app Flutter estará comunicándose perfectamente con el backend MySQL.

**Próximos pasos sugeridos:**
1. Probar todas las funcionalidades
2. Hacer pruebas de estrés (muchas ventas, alertas)
3. Probar flujos de error (vender más de lo disponible)
4. Implementar funcionalidades adicionales

**¡A disfrutar de Huevify! 🥚📱**
