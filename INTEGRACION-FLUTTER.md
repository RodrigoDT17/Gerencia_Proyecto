# 🔗 Integración Flutter-Backend - Huevify

## ✅ Cambios Realizados

### 1. Adaptación de `UserModel`
**Archivo:** `lib/data/models/user_model.dart`

**Problema:** El modelo esperaba campos que el backend NO envía:
- ❌ `apellido` 
- ❌ `fechaCreacion`
- ❌ `activo`

**Solución:** Se eliminaron estos campos del modelo para coincidir con la respuesta del backend:

```json
{
  "token": "eyJ...",
  "user": {
    "id": 1,
    "email": "admin@huevify.com",
    "nombre": "Administrador",
    "rol": "admin"
  }
}
```

**Cambios en el código:**
- Eliminados campos: `apellido`, `fechaCreacion`, `activo`
- Actualizado `fromJson()` para mapear solo los campos que el backend envía
- Simplificado `toJson()` y `copyWith()`
- Cambiado rol de `"administrador"` a `"admin"` en los getters

### 2. Adaptación de `AuthRepository`
**Archivo:** `lib/data/repositories/auth_repository.dart`

**Cambios:**
- Eliminado parámetro `apellido` del método `register()`
- Actualizado body de registro para no enviar `apellido`

### 3. Adaptación de `LoteModel`
**Archivo:** `lib/data/models/lote_model.dart`

**Problema:** El backend usa `snake_case` pero el modelo esperaba `camelCase`:

| Backend (snake_case) | Flutter (camelCase original) |
|---------------------|------------------------------|
| `fecha_recepcion` | `fechaIngreso` |
| `cantidad_inicial` | `cantidadInicial` |
| `cantidad_actual` | `cantidadActual` |
| `fecha_caducidad` | `fechaCaducidad` |
| `precio_compra` | `precioCompra` |
| `proveedor` | `proveedor` |

**Solución:**
- Actualizado `fromJson()` para mapear campos de `snake_case` a propiedades `camelCase`
- Actualizado `toJson()` para enviar datos en formato `snake_case` al backend
- Campo `origen` ahora toma el valor de `proveedor` (backend no tiene campo `origen`)
- Campos `activo`, `mermas`, `fechaCreacion` tienen valores por defecto (backend no los envía)

### 4. Adaptación de `VentaModel`
**Archivo:** `lib/data/models/venta_model.dart`

**Mapeo de campos:**

| Backend | Flutter |
|---------|---------|
| `lote_id` | `loteId` |
| `usuario_id` | `usuarioId` |
| `cantidad_jabas` | `cantidad` |
| `tipo_venta` | `tipoVenta` |
| `precio_unitario` | `precioUnitario` |
| `precio_total` | `precioTotal` |
| `fecha` | `fechaVenta` |

**Cambios:**
- Actualizado `fromJson()` y `toJson()` para mapear `snake_case` ↔ `camelCase`
- Campo `anulada` tiene valor por defecto `false` (backend no lo maneja)
- `fechaCreacion` usa el valor de `fecha`

### 5. Adaptación de `AlertaModel`
**Archivo:** `lib/data/models/alerta_model.dart`

**Mapeo de campos:**

| Backend | Flutter |
|---------|---------|
| `lote_id` | `loteId` |
| `fecha_creacion` | `fechaCreacion` |
| `fecha_atendida` | `fechaAtendida` |

**Cambios:**
- Actualizado `fromJson()` y `toJson()` para mapear correctamente

---

## 🎯 Próximos Pasos

### Paso 1: Probar Conexión Backend ✅
El backend ya está corriendo en `http://localhost:3000`.

Verificar que sigue funcionando:
```bash
curl http://localhost:3000/api/health
```

### Paso 2: Ejecutar App Flutter 🚀

#### Opción A: Emulador Android
```bash
cd huevify
flutter run
```

#### Opción B: Chrome (Web)
```bash
cd huevify
flutter run -d chrome
```

#### Opción C: Dispositivo físico
1. Conectar dispositivo por USB
2. Habilitar depuración USB
3. `flutter run`

### Paso 3: Probar Login 🔐

**Credenciales de prueba:**
- **Administrador:**
  - Email: `admin@huevify.com`
  - Password: `admin123`
  
- **Vendedor:**
  - Email: `vendedor@huevify.com`
  - Password: `vendedor123`

**Flujo esperado:**
1. Abrir app
2. Ingresar email y password
3. Flutter enviará POST a `http://localhost:3000/api/auth/login`
4. Backend responderá con token JWT
5. Token se guardará en `StorageService`
6. App navegará al dashboard

### Paso 4: Verificar Funcionalidades 📋

#### a) Ver Lotes (FIFO)
- Navegar a sección "Lotes"
- Verificar que se muestren los 4 lotes de prueba
- Orden esperado: por fecha de caducidad (más próximos primero)

#### b) Registrar Venta
- Seleccionar un lote
- Ingresar cantidad
- Seleccionar tipo (mayorista/minorista)
- Opcional: nombre del cliente
- Enviar

**Validaciones esperadas:**
- ✅ Stock suficiente
- ❌ Error si cantidad > stock disponible
- ✅ Precio automático según tipo de venta

#### c) Ver Alertas
- Navegar a sección "Alertas"
- Verificar que se muestren las 4 alertas de prueba:
  - ⚠️ Alta: Lote próximo a caducar (5 días)
  - 📉 Media: Stock bajo
  - ⏰ Media: Caduca en 10 días
  - ℹ️ Baja: Nuevo lote registrado (atendida)

#### d) Marcar Alerta como Atendida
- Seleccionar una alerta pendiente
- Marcar como atendida
- Verificar que desaparece de pendientes

#### e) Registrar Merma
- Seleccionar un lote
- Ingresar cantidad de merma
- Motivo: "Rotos en transporte"
- Enviar

**Validación esperada:**
- ✅ Stock se reduce
- ✅ Se genera alerta si stock < mínimo

---

## 🔍 Puntos de Atención

### URLs y Conectividad

#### Si usas emulador Android:
El backend en `localhost:3000` debe ser accesible como:
- ✅ `http://10.0.2.2:3000/api` (IP especial del emulador)

**Cambio necesario en `api_constants.dart`:**
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

#### Si usas dispositivo físico:
Necesitas la IP de tu PC en la red local:

**Windows (PowerShell):**
```powershell
ipconfig
# Buscar "IPv4 Address" de tu adaptador WiFi/Ethernet
```

**Ejemplo:** Si tu IP es `192.168.1.100`

**Cambio en `api_constants.dart`:**
```dart
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

#### Si usas Chrome (Web):
`localhost:3000` funciona directo sin cambios.

---

## 🐛 Troubleshooting

### Error: "Connection refused" o "SocketException"

**Posibles causas:**
1. Backend no está corriendo
2. URL incorrecta para el dispositivo/emulador
3. Firewall bloqueando conexión

**Soluciones:**
```bash
# 1. Verificar backend está corriendo
cd huevify-backend
npm start

# 2. Verificar en navegador
# Abrir: http://localhost:3000/api/health

# 3. Permitir en firewall (Windows)
# Panel de Control → Firewall → Permitir app → Node.js
```

### Error: "Invalid JSON" o "type mismatch"

**Causa:** Campo del backend no coincide con modelo Flutter

**Solución:** Verificar logs del backend:
```bash
cd huevify-backend
npm start
# Ver qué JSON se está enviando
```

Luego ajustar el `fromJson()` del modelo correspondiente.

### Error: "401 Unauthorized"

**Causa:** Token no se está enviando o es inválido

**Verificar:**
1. Login se completó exitosamente
2. Token se guardó en `StorageService`
3. `ApiService` tiene el token configurado

**Debug:**
```dart
// En auth_repository.dart después de login
print('Token guardado: $token');
```

---

## 📊 Datos de Prueba en Base de Datos

### Usuarios (2)
| ID | Email | Nombre | Rol | Password |
|----|-------|--------|-----|----------|
| 1 | admin@huevify.com | Administrador | admin | admin123 |
| 2 | vendedor@huevify.com | Vendedor García | vendedor | vendedor123 |

### Lotes (4)
| Código | Proveedor | Stock Actual | Caducidad | Estado |
|--------|-----------|--------------|-----------|--------|
| LOTE-2025-001 | Granja San Juan | 1440 | +10 días | ⚠️ Atención |
| LOTE-2025-002 | Avícola del Norte | 1800 | +15 días | ✅ Normal |
| LOTE-2025-003 | Granja Los Álamos | 200 | +5 días | 🚨 Crítico |
| LOTE-2025-004 | Huevos del Valle | 2400 | +25 días | ✅ Óptimo |

### Ventas (5)
| Fecha | Tipo | Cantidad | Total | Lote | Vendedor |
|-------|------|----------|-------|------|----------|
| -2 días | mayorista | 50 | S/. 500 | LOTE-001 | vendedor@... |
| -2 días | minorista | 10 | S/. 120 | LOTE-001 | vendedor@... |
| -1 día | mayorista | 100 | S/. 900 | LOTE-002 | vendedor@... |
| -1 día | mayorista | 1215 | S/. 10,935 | LOTE-003 | vendedor@... |
| Hoy | mayorista | 100 | S/. 900 | LOTE-004 | vendedor@... |

### Alertas (4)
| Tipo | Prioridad | Mensaje | Atendida |
|------|-----------|---------|----------|
| caducidad | 🔴 Alta | Lote LOTE-003 próximo a caducar (5 días) | No |
| stock_minimo | 🟡 Media | Lote LOTE-003 por debajo de stock mínimo | No |
| caducidad | 🟡 Media | Lote LOTE-001 caduca en 10 días | No |
| sistema | 🟢 Baja | Nuevo lote LOTE-004 registrado | Sí |

---

## ✅ Checklist de Integración

- [x] Backend corriendo en puerto 3000
- [x] Base de datos MySQL creada y poblada
- [x] UserModel adaptado a respuesta del backend
- [x] LoteModel mapeando snake_case ↔ camelCase
- [x] VentaModel mapeando snake_case ↔ camelCase
- [x] AlertaModel mapeando snake_case ↔ camelCase
- [x] AuthRepository sin campo apellido
- [ ] Configurar URL correcta según dispositivo
- [ ] Ejecutar flutter run
- [ ] Probar login exitoso
- [ ] Verificar navegación post-login
- [ ] Probar obtener lista de lotes
- [ ] Probar registrar venta
- [ ] Probar ver alertas
- [ ] Probar marcar alerta como atendida
- [ ] Probar registrar merma

---

## 🎉 Resultado Esperado

Después de estos pasos, tendrás:

1. ✅ Backend MySQL corriendo con datos de prueba
2. ✅ App Flutter conectada al backend
3. ✅ Login funcional con JWT
4. ✅ CRUD completo de lotes, ventas y alertas
5. ✅ Sistema de alertas automáticas funcionando
6. ✅ Validaciones de stock y caducidad operativas

**¡Todo listo para empezar a usar Huevify! 🥚**
