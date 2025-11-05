# 📱 Guía: Probar Huevify en tu Celular

## ✅ Configuración Completada

Se ha actualizado la URL del backend en Flutter para usar tu IP local:
- **IP de tu PC**: `192.168.1.200`
- **URL configurada**: `http://192.168.1.200:3000/api`

---

## 📋 Pasos para Probar en tu Celular

### 1. Configurar el Firewall de Windows

Para que tu celular pueda conectarse al backend en tu PC, necesitas permitir conexiones en el puerto 3000:

#### Opción A: Regla Rápida (Recomendado)
```powershell
# Ejecutar PowerShell como Administrador y pegar:
New-NetFirewallRule -DisplayName "Node.js Server Port 3000" -Direction Inbound -LocalPort 3000 -Protocol TCP -Action Allow
```

#### Opción B: Interfaz Gráfica
1. Abrir "Panel de Control"
2. Ir a "Sistema y Seguridad" → "Firewall de Windows Defender"
3. Clic en "Configuración avanzada"
4. Clic en "Reglas de entrada" (lado izquierdo)
5. Clic en "Nueva regla..." (lado derecho)
6. Seleccionar "Puerto" → Siguiente
7. Seleccionar "TCP", puerto específico: `3000` → Siguiente
8. Seleccionar "Permitir la conexión" → Siguiente
9. Marcar todas las casillas (Dominio, Privado, Público) → Siguiente
10. Nombre: "Node.js Backend Puerto 3000" → Finalizar

---

### 2. Verificar que el Backend está Corriendo

En tu PC, asegúrate de que el backend esté activo:

```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify-backend"
npm start
```

**Salida esperada:**
```
✅ Conectado a MySQL exitosamente
🚀 Servidor corriendo en http://localhost:3000
```

**Dejar esta terminal abierta** mientras pruebas en el celular.

---

### 3. Probar Conexión desde el Celular

Antes de instalar la app, verifica que tu celular puede alcanzar el backend:

1. **Conecta tu celular a la misma red WiFi** que tu PC
2. Abre el **navegador** en tu celular
3. Ingresa esta URL:
   ```
   http://192.168.1.200:3000/api/health
   ```
4. Deberías ver:
   ```json
   {"status":"ok"}
   ```

Si **NO funciona**, verifica:
- ✅ Celular y PC están en la misma red WiFi
- ✅ Firewall configurado correctamente
- ✅ Backend está corriendo
- ✅ IP correcta (192.168.1.200)

---

### 4. Conectar tu Celular en Modo Depuración

#### Para Android:

**Paso 1: Habilitar Opciones de Desarrollador**
1. Ir a "Ajustes" → "Acerca del teléfono"
2. Tocar 7 veces en "Número de compilación" o "Versión MIUI"
3. Aparecerá mensaje "Ya eres un desarrollador"

**Paso 2: Habilitar Depuración USB**
1. Ir a "Ajustes" → "Opciones de desarrollador"
2. Activar "Depuración USB"
3. (Opcional) Activar "Instalación vía USB"

**Paso 3: Conectar por USB**
1. Conectar celular a la PC con cable USB
2. En el celular, aparecerá notificación "Permitir depuración USB"
3. Marcar "Permitir siempre desde este equipo"
4. Presionar "Permitir"

---

### 5. Verificar que Flutter Detecta tu Celular

En tu PC, ejecutar:

```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify"
flutter devices
```

**Salida esperada:**
```
2 connected devices:

SM A125F (mobile) • R5CRB0XXXXX • android-arm64 • Android 13 (API 33)
Chrome (web)      • chrome      • web-javascript • Google Chrome 119.0
```

Si **NO aparece tu celular**:
1. Desconectar y reconectar el cable USB
2. Cambiar el cable USB (algunos solo cargan, no transfieren datos)
3. Cambiar el puerto USB de la PC
4. En el celular, cambiar "Cargar dispositivo" → "Transferencia de archivos"

---

### 6. Instalar y Ejecutar la App en tu Celular

```powershell
cd "d:\MIS_DOCUMENTOS\DOCUMENTOS\hhhhh\CURSOS 2025-II\GERENCIA DE LA TECNOLOGIA DE LA INFORMACION\PROYECTO\huevify"
flutter run
```

Flutter detectará automáticamente tu celular y preguntará:
```
Multiple devices found:
[1]: SM A125F (R5CRB0XXXXX)
[2]: Chrome (chrome)

Please choose one (or "q" to quit):
```

**Escribe `1` y presiona Enter** para instalar en tu celular.

---

### 7. Probar la Aplicación

Una vez instalada, la app se abrirá automáticamente en tu celular.

**Credenciales de prueba:**
- **Email**: `admin@huevify.com`
- **Password**: `admin123`

**Flujo esperado:**
1. ✅ La app se abre en la pantalla de login
2. ✅ Ingresas las credenciales
3. ✅ Presionas "Iniciar Sesión"
4. ✅ El backend (en tu PC) recibe la solicitud
5. ✅ Responde con el token JWT
6. ✅ La app guarda el token
7. ✅ Navegas al dashboard

**Funcionalidades a probar:**
- 📋 Ver lista de lotes (4 disponibles)
- 💰 Registrar una venta
- ⚠️ Ver alertas (4 disponibles)
- ✓ Marcar alerta como atendida
- 📉 Registrar una merma

---

## 🔍 Solución de Problemas

### Error: "SocketException: Connection refused"

**Causa**: El celular no puede conectarse al backend en la PC.

**Verificar:**
1. ✅ Backend corriendo: `npm start`
2. ✅ Misma red WiFi
3. ✅ Firewall configurado
4. ✅ URL correcta en `api_constants.dart`
5. ✅ Probar en navegador del celular: `http://192.168.1.200:3000/api/health`

### El celular se conecta al navegador pero NO a la app

**Posible causa**: Problema con HTTP (no HTTPS) en Android.

**Solución**: Agregar configuración de seguridad en Android:

1. Crear archivo: `android/app/src/main/res/xml/network_security_config.xml`
   ```xml
   <?xml version="1.0" encoding="utf-8"?>
   <network-security-config>
       <domain-config cleartextTrafficPermitted="true">
           <domain includeSubdomains="true">192.168.1.200</domain>
       </domain-config>
   </network-security-config>
   ```

2. Editar `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <application
       android:networkSecurityConfig="@xml/network_security_config"
       ...>
   ```

3. Ejecutar nuevamente:
   ```powershell
   flutter run
   ```

### Error: "Unable to open development target"

**Causa**: Flutter no detecta el celular.

**Solución**:
```powershell
# Reiniciar servidor ADB
adb kill-server
adb start-server
adb devices

# Verificar nuevamente
flutter devices
```

### La app se instala pero se cierra inmediatamente

**Causa**: Error en tiempo de ejecución.

**Ver logs**:
```powershell
flutter logs
```

Buscar líneas con "ERROR" o "EXCEPTION" para identificar el problema.

---

## 📊 Monitoreo en Tiempo Real

### Ver Logs del Backend (en PC)
La terminal donde corre `npm start` mostrará todas las peticiones:
```
POST /api/auth/login - 200 - 345ms
GET /api/lotes - 200 - 89ms
POST /api/ventas - 201 - 156ms
```

### Ver Logs de Flutter (en PC)
La terminal donde corre `flutter run` mostrará logs de la app:
```
flutter: Login exitoso
flutter: Token guardado: eyJ...
flutter: Lotes cargados: 4
```

---

## ✅ Checklist Final

Antes de empezar:
- [ ] PC y celular en la **misma red WiFi**
- [ ] Firewall permite puerto 3000
- [ ] Backend corriendo (`npm start`)
- [ ] URL actualizada a `http://192.168.1.200:3000/api`
- [ ] Depuración USB habilitada en celular
- [ ] Celular conectado por USB
- [ ] `flutter devices` muestra el celular

Durante la instalación:
- [ ] `flutter run` ejecutado
- [ ] App instalándose en celular (puede tardar 2-5 minutos)
- [ ] App se abre automáticamente
- [ ] Login exitoso
- [ ] Dashboard se muestra correctamente

---

## 🎯 Ventajas de Probar en Celular

✅ **Rendimiento real**: Verás el performance en un dispositivo físico
✅ **Pruebas de UI**: Verificarás que los elementos se ven bien en pantalla táctil
✅ **Gestos nativos**: Podrás probar swipes, taps largos, etc.
✅ **Conexión de red**: Validarás que la comunicación HTTP funciona correctamente
✅ **Experiencia de usuario**: Sentirás cómo será usar la app en producción

---

## 🚀 Próximos Pasos

Una vez que funcione en tu celular:

1. **Desarrollo continuo**: Deja el celular conectado, los cambios se aplicarán con **Hot Reload** (presiona `r` en la terminal)

2. **Generar APK de prueba** (opcional):
   ```powershell
   flutter build apk --debug
   ```
   El APK estará en: `build/app/outputs/flutter-apk/app-debug.apk`
   Puedes compartirlo con otros para probar.

3. **Generar APK de producción** (cuando esté listo):
   ```powershell
   flutter build apk --release
   ```

---

## 📞 Si Necesitas Ayuda

Si algo no funciona, verifica:
1. ✅ Logs del backend (terminal `npm start`)
2. ✅ Logs de Flutter (terminal `flutter run`)
3. ✅ Prueba en navegador del celular: `http://192.168.1.200:3000/api/health`
4. ✅ Verifica el firewall con: `Test-NetConnection -ComputerName 192.168.1.200 -Port 3000`

---

## 🎉 ¡Listo para Probar!

Con esta configuración, tu celular podrá comunicarse con el backend en tu PC y probarás Huevify en un dispositivo real. 

**¡Mucho éxito! 📱🥚**
