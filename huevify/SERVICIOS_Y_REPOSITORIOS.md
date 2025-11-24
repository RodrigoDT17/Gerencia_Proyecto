# 🌐 Servicios API REST y Repositorios - Huevify

## 📦 Archivos Creados

### **Servicios (`lib/data/services/`)**

#### 1. `api_service.dart` - Cliente HTTP Base
Servicio centralizado para comunicación con la API REST.

**Características:**
- ✅ Cliente HTTP con timeout configurable
- ✅ Gestión automática de tokens JWT
- ✅ Métodos HTTP completos: GET, POST, PUT, DELETE
- ✅ Manejo centralizado de errores
- ✅ Respuestas tipadas con `ApiResponse`
- ✅ Soporte para query parameters
- ✅ Headers automáticos (Content-Type, Authorization)

**Manejo de errores:**
- 🔴 400 Bad Request → Extrae mensaje del servidor
- 🔴 401 Unauthorized → Limpia token automáticamente
- 🔴 403 Forbidden → Error de permisos
- 🔴 404 Not Found → Recurso no encontrado
- 🔴 500 Internal Error → Error del servidor
- 🔴 Sin conexión → Mensaje amigable
- 🔴 Timeout → Mensaje específico

**Ejemplo de uso:**
```dart
final apiService = ApiService();
apiService.setAuthToken('jwt_token_here');

// GET
final response = await apiService.get('/lotes');
if (response.isSuccess) {
  final data = response.data;
}

// POST
final response = await apiService.post(
  '/ventas',
  body: {'cantidad': 100, 'loteId': 1},
);

// PUT
final response = await apiService.put(
  '/lotes/1',
  body: updatedData,
);

// DELETE
final response = await apiService.delete('/lotes/1');
```

---

#### 2. `storage_service.dart` - Almacenamiento Local
Servicio para persistencia de datos usando SharedPreferences.

**Características:**
- ✅ Singleton pattern
- ✅ Operaciones básicas: String, Int, Bool, Double, List
- ✅ Operaciones avanzadas: Objetos JSON, Listas de objetos
- ✅ Métodos específicos para Huevify:
  - Token de autenticación
  - Datos del usuario
  - Configuración de la app
  - Cache de lotes, ventas, alertas

**Métodos principales:**
```dart
final storage = await StorageService.getInstance();

// Token
await storage.saveAuthToken('token');
final token = storage.getAuthToken();

// Usuario
await storage.saveUserData(userJson);
final user = storage.getUserData();

// Cache
await storage.cacheLotes(lotesJson);
final lotes = storage.getCachedLotes();

// Sesión
storage.isAuthenticated(); // true/false
await storage.logout(); // Limpia token y usuario
```

---

### **Repositorios (`lib/data/repositories/`)**

#### 1. `auth_repository.dart` - Autenticación
Gestiona login, registro, logout y sesión.

**Métodos:**
- ✅ `login()` → Inicia sesión con email/password
- ✅ `register()` → Registra nuevo usuario
- ✅ `logout()` → Cierra sesión
- ✅ `isAuthenticated()` → Verifica sesión activa
- ✅ `getCurrentUser()` → Obtiene usuario actual
- ✅ `validateToken()` → Valida token con servidor
- ✅ `refreshToken()` → Refresca token expirado
- ✅ `restoreSession()` → Restaura sesión al iniciar app

**Clase `AuthResult`:**
```dart
AuthResult {
  bool success;
  UserModel? user;
  String? token;
  String? error;
}
```

**Ejemplo:**
```dart
final result = await authRepo.login(
  email: 'admin@huevify.com',
  password: 'password123',
);

if (result.isSuccess) {
  print('Bienvenido ${result.user!.nombreCompleto}');
  // Token ya está guardado y configurado
} else {
  print('Error: ${result.error}');
}
```

---

#### 2. `lote_repository.dart` - Gestión de Lotes
Operaciones CRUD y consultas sobre inventario de lotes.

**Métodos principales:**
- ✅ `getAllLotes()` → Todos los lotes
- ✅ `getLotesActivos()` → Solo activos con stock
- ✅ `getLotesPorCaducar(diasAlerta)` → Próximos a caducar
- ✅ `getLoteById(id)` → Lote específico
- ✅ `createLote(lote)` → Crear nuevo
- ✅ `updateLote(id, lote)` → Actualizar
- ✅ `deleteLote(id)` → Eliminar (admin)
- ✅ `registrarMerma(loteId, cantidad)` → Pérdidas
- ✅ `descontarStock(loteId, cantidad)` → Venta
- ✅ `getStockTotal()` → Stock total disponible

**Cache automático:**
- Guarda lotes en storage local
- Retorna cache si hay error de red
- Se puede limpiar con `clearCache()`

**Ejemplo:**
```dart
// Listar lotes activos
final lotes = await loteRepo.getLotesActivos();

// Crear lote
final nuevoLote = LoteModel(
  fechaIngreso: DateTime.now(),
  cantidadInicial: 500,
  cantidadActual: 500,
  fechaCaducidad: DateTime.now().add(Duration(days: 15)),
  origen: 'Costa',
  fechaCreacion: DateTime.now(),
);
final created = await loteRepo.createLote(nuevoLote);

// Registrar merma
await loteRepo.registrarMerma(
  loteId: 1,
  cantidad: 10,
  motivo: 'Rotura',
);
```

---

#### 3. `venta_repository.dart` - Gestión de Ventas
Registro y consultas de ventas.

**Métodos principales:**
- ✅ `getAllVentas()` → Todas las ventas
- ✅ `getVentasDiarias()` → Ventas de hoy
- ✅ `getVentasSemanales()` → Última semana
- ✅ `getVentasPorFecha(desde, hasta)` → Rango
- ✅ `getVentaById(id)` → Venta específica
- ✅ `registrarVenta(venta)` → Nueva venta (FIFO automático)
- ✅ `anularVenta(id)` → Anular (admin)

**Métodos de reporte:**
- ✅ `getTotalVentas(desde, hasta)` → Monto total S/
- ✅ `getCantidadVendida(desde, hasta)` → Cantidad total
- ✅ `getVentasPorTipo(desde, hasta)` → Mayorista vs Minorista

**Ejemplo:**
```dart
// Registrar venta (backend aplica FIFO automáticamente)
final venta = VentaModel(
  loteId: 1, // El backend lo ajustará con FIFO
  usuarioId: currentUser.id!,
  cantidad: 150,
  tipoVenta: 'mayorista',
  precioUnitario: 0.50,
  precioTotal: 75.00,
  cliente: 'Bodega Central',
  fechaVenta: DateTime.now(),
  fechaCreacion: DateTime.now(),
);

final result = await ventaRepo.registrarVenta(venta);

// Reporte semanal
final hoy = DateTime.now();
final hace7dias = hoy.subtract(Duration(days: 7));
final total = await ventaRepo.getTotalVentas(
  desde: hace7dias,
  hasta: hoy,
);
print('Total vendido esta semana: S/ $total');
```

---

#### 4. `alerta_repository.dart` - Sistema de Alertas
Gestión de alertas de caducidad y stock.

**Métodos principales:**
- ✅ `getAllAlertas()` → Todas las alertas
- ✅ `getAlertasPendientes()` → Solo pendientes
- ✅ `getAlertaById(id)` → Alerta específica
- ✅ `marcarAtendida(id)` → Marcar como atendida
- ✅ `generarAlertas()` → Solicitar generación automática

**Métodos de conteo:**
- ✅ `contarAlertasPendientes()` → Total pendientes
- ✅ `contarAlertasPorPrioridad()` → {alta, media, baja}
- ✅ `contarAlertasPorTipo()` → {caducidad, stock_minimo}

**Ejemplo:**
```dart
// Obtener alertas pendientes
final alertas = await alertaRepo.getAlertasPendientes();

// Contar por prioridad
final conteo = await alertaRepo.contarAlertasPorPrioridad();
print('Alertas altas: ${conteo['alta']}');

// Marcar como atendida
await alertaRepo.marcarAtendida(alertaId);

// Generar alertas automáticas
final nuevasAlertas = await alertaRepo.generarAlertas();
```

---

#### 5. `configuracion_repository.dart` - Configuración
Gestión de parámetros del sistema.

**Métodos principales:**
- ✅ `getConfiguracion()` → Configuración actual
- ✅ `updateConfiguracion(config)` → Actualizar todo
- ✅ `updateStockMinimo(cantidad)` → Solo stock mínimo
- ✅ `updateDiasAlertaCaducidad(dias)` → Solo días alerta
- ✅ `updateNombreEmpresa(nombre)` → Solo nombre
- ✅ `restoreDefaults()` → Valores por defecto

**Ejemplo:**
```dart
// Obtener configuración
final config = await configRepo.getConfiguracion();

// Actualizar stock mínimo
await configRepo.updateStockMinimo(150);

// Actualizar días de alerta
await configRepo.updateDiasAlertaCaducidad(5);

// Restaurar defaults
await configRepo.restoreDefaults();
```

---

## 🎯 ServiceLocator - Gestión Centralizada

Archivo: `service_locator.dart`

Singleton que inicializa y proporciona acceso a todos los servicios y repositorios.

**Uso:**
```dart
// Inicializar en main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final serviceLocator = await ServiceLocator.getInstance();
  runApp(MyApp());
}

// Usar en cualquier parte de la app
final sl = await ServiceLocator.getInstance();

// Acceder a repositorios
final authRepo = sl.authRepository;
final loteRepo = sl.loteRepository;
final ventaRepo = sl.ventaRepository;
final alertaRepo = sl.alertaRepository;
final configRepo = sl.configuracionRepository;

// Acceder a servicios
final apiService = sl.apiService;
final storageService = sl.storageService;

// Limpiar caches
await sl.clearAllCaches();
```

---

## 📊 Resumen de Implementación

| Componente | Archivo | Métodos | Descripción |
|------------|---------|---------|-------------|
| **API Service** | `api_service.dart` | 4 HTTP + 5 auxiliares | Cliente HTTP base |
| **Storage Service** | `storage_service.dart` | 20+ métodos | Persistencia local |
| **Auth Repo** | `auth_repository.dart` | 8 métodos | Autenticación |
| **Lote Repo** | `lote_repository.dart` | 11 métodos | Inventario |
| **Venta Repo** | `venta_repository.dart` | 10 métodos | Ventas |
| **Alerta Repo** | `alerta_repository.dart` | 8 métodos | Alertas |
| **Config Repo** | `configuracion_repository.dart` | 8 métodos | Configuración |

**Total:** 7 archivos principales + 3 barrels + 1 service locator = **11 archivos**

---

## 🔄 Flujo de Datos Completo

```
┌─────────────────────────────────────────────────┐
│          PRESENTACIÓN (UI)                      │
│  Providers/Controllers/ViewModels               │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│          REPOSITORIOS                           │
│  - AuthRepository                               │
│  - LoteRepository                               │
│  - VentaRepository                              │
│  - AlertaRepository                             │
│  - ConfiguracionRepository                      │
│                                                  │
│  Lógica de acceso a datos                       │
│  Cache local automático                         │
└──────────────┬────────────────┬─────────────────┘
               │                │
               ▼                ▼
    ┌─────────────────┐  ┌──────────────────┐
    │   API Service   │  │ Storage Service  │
    │   (HTTP)        │  │ (Local)          │
    └────────┬────────┘  └────────┬─────────┘
             │                     │
             ▼                     ▼
    ┌──────────────────┐  ┌────────────────┐
    │  Backend REST    │  │ SharedPrefs    │
    │  (MySQL)         │  │ (Cache)        │
    └──────────────────┘  └────────────────┘
```

---

## ✅ Características Implementadas

**Gestión de Errores:**
- ✅ Try-catch en todos los métodos
- ✅ Fallback a cache local
- ✅ Mensajes de error descriptivos
- ✅ Manejo de timeouts y sin conexión

**Performance:**
- ✅ Cache automático en storage local
- ✅ Singleton pattern para servicios
- ✅ Lazy initialization
- ✅ Métodos de limpieza de cache

**Seguridad:**
- ✅ Tokens JWT automáticos
- ✅ Limpieza de sesión al 401
- ✅ Validación de tokens
- ✅ Refresh token

**Funcionalidades CORE:**
- ✅ Login/Registro/Logout
- ✅ CRUD completo de lotes
- ✅ Registro de ventas con FIFO
- ✅ Sistema de alertas
- ✅ Configuración persistente
- ✅ Reportes y métricas

---

## 📦 Dependencias Necesarias

```yaml
dependencies:
  http: ^1.2.0                    # Cliente HTTP
  shared_preferences: ^2.2.2      # Storage local
  intl: ^0.19.0                   # Formateo (ya instalado)
```

**Estado:** ✅ Instaladas

---

## 🚀 Próximos Pasos

1. ⏳ Crear casos de uso (Domain layer)
2. ⏳ Implementar gestión de estado (Provider/Riverpod)
3. ⏳ Diseñar pantallas de UI
4. ⏳ Integrar repositorios con UI
5. ⏳ Testing (unit tests para repositorios)

---

**Fecha:** 3 de noviembre de 2025  
**Fase:** Opción C - Servicios API REST y Repositorios ✅ COMPLETADA
