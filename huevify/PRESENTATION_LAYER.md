# 🎨 Capa de Presentación (Presentation Layer) - Huevify

## 📦 Estructura Creada

```
lib/presentation/
├── providers/                    # Gestión de estado (Provider)
│   ├── auth_provider.dart       # Estado de autenticación
│   ├── lote_provider.dart       # Estado de lotes
│   ├── venta_provider.dart      # Estado de ventas
│   ├── alerta_provider.dart     # Estado de alertas
│   └── providers.dart           # Barrel file
│
├── screens/                      # Pantallas principales
│   ├── login_screen.dart        # Pantalla de login
│   ├── dashboard_screen.dart    # Dashboard principal
│   └── screens.dart             # Barrel file
│
└── widgets/                      # Widgets reutilizables (pendiente)
    └── (por crear)
```

---

## ✅ **Lo implementado hasta ahora:**

### **1. PROVIDERS (Gestión de Estado)**

#### **AuthProvider** 
Maneja autenticación y sesión del usuario.

**Estado:**
```dart
- UserEntity? currentUser
- bool isLoading
- String? errorMessage
- bool isAuthenticated
- bool isAdmin (getter)
- bool isVendedor (getter)
```

**Métodos:**
```dart
init()                              // Restaura sesión
login(email, password) → bool       // Inicia sesión
logout() → void                     // Cierra sesión
clearError() → void                 // Limpia errores
```

**Uso:**
```dart
final authProvider = context.watch<AuthProvider>();

// Login
final success = await authProvider.login(email, password);
if (success) {
  print('Usuario: ${authProvider.currentUser!.nombreCompleto}');
}

// Logout
await authProvider.logout();

// Verificar permisos
if (authProvider.isAdmin) {
  // Mostrar opciones de admin
}
```

---

#### **LoteProvider**
Maneja el inventario de lotes.

**Estado:**
```dart
- List<LoteEntity> lotes
- bool isLoading
- String? errorMessage
- String? successMessage
```

**Getters computados:**
```dart
lotesFifo                    // Lotes ordenados por FIFO
lotesProximosCaducar         // Lotes próximos a caducar
stockTotal                   // Stock total disponible
```

**Métodos:**
```dart
loadLotes() → void                           // Carga lotes activos
crearLote(...) → bool                        // Crea nuevo lote
registrarMerma(loteId, cantidad, motivo) → bool  // Registra pérdidas
clearMessages() → void                        // Limpia mensajes
```

**Uso:**
```dart
final loteProvider = context.watch<LoteProvider>();

// Cargar lotes
await loteProvider.loadLotes();

// Mostrar stock total
print('Stock: ${loteProvider.stockTotal} huevos');

// Crear lote
final success = await loteProvider.crearLote(
  fechaIngreso: DateTime.now(),
  cantidadInicial: 500,
  fechaCaducidad: DateTime.now().add(Duration(days: 15)),
  origen: 'Costa',
);
```

---

#### **VentaProvider**
Maneja el registro y consulta de ventas.

**Estado:**
```dart
- List<VentaEntity> ventas
- bool isLoading
- String? errorMessage
- String? successMessage
```

**Getters computados:**
```dart
totalVendidoHoy              // Total en soles hoy
cantidadVendidaHoy           // Cantidad de huevos vendidos
ventasMayoristas             // Ventas mayoristas activas
ventasMinoristas             // Ventas minoristas activas
```

**Métodos:**
```dart
loadVentasDiarias() → void                    // Carga ventas de hoy
registrarVenta(...) → bool                     // Registra venta
clearMessages() → void                         // Limpia mensajes
```

**Uso:**
```dart
final ventaProvider = context.watch<VentaProvider>();

// Cargar ventas del día
await ventaProvider.loadVentasDiarias();

// Mostrar totales
print('Vendido hoy: S/ ${ventaProvider.totalVendidoHoy}');
print('Cantidad: ${ventaProvider.cantidadVendidaHoy} huevos');

// Registrar venta
await ventaProvider.registrarVenta(
  loteId: 1,
  usuarioId: currentUser.id!,
  cantidad: 150,
  tipoVenta: 'mayorista',
  precioUnitario: 0.50,
  cliente: 'Bodega Central',
);
```

---

#### **AlertaProvider**
Maneja las alertas del sistema.

**Estado:**
```dart
- List<AlertaEntity> alertas
- bool isLoading
- String? errorMessage
```

**Getters computados:**
```dart
totalAlertasPendientes       // Total de alertas
alertasAltas                 // Prioridad alta
alertasMedias                // Prioridad media
alertasBajas                 // Prioridad baja
alertasCaducidad             // Alertas de caducidad
alertasStockMinimo           // Alertas de stock bajo
hayCriticas                  // Hay alertas críticas (bool)
```

**Métodos:**
```dart
loadAlertasPendientes() → void        // Carga alertas
marcarAtendida(alertaId) → bool       // Marca como atendida
clearError() → void                    // Limpia error
```

**Uso:**
```dart
final alertaProvider = context.watch<AlertaProvider>();

// Cargar alertas
await alertaProvider.loadAlertasPendientes();

// Mostrar badge
Badge(
  label: Text('${alertaProvider.totalAlertasPendientes}'),
  isLabelVisible: alertaProvider.totalAlertasPendientes > 0,
);

// Verificar si hay críticas
if (alertaProvider.hayCriticas) {
  showDialog(...); // Mostrar alerta urgente
}
```

---

### **2. PANTALLAS (Screens)**

#### **LoginScreen**
Pantalla de autenticación con diseño moderno.

**Características:**
- ✅ Gradiente naranja temático
- ✅ Logo con ícono de huevo
- ✅ Formulario con validaciones
- ✅ Toggle para mostrar/ocultar contraseña
- ✅ Mensaje de error reactivo
- ✅ Loading state en botón
- ✅ Credenciales demo visibles
- ✅ Animación de carga

**Validaciones:**
- Email no vacío y formato válido
- Contraseña mínimo 6 caracteres

**Flujo:**
1. Usuario ingresa email y contraseña
2. Presiona "INICIAR SESIÓN"
3. AuthProvider valida con backend
4. Si exitoso → navega a Dashboard
5. Si falla → muestra error

---

#### **DashboardScreen**
Pantalla principal con overview del sistema.

**Componentes:**
1. **AppBar** con:
   - Título "Dashboard"
   - Badge de alertas con contador
   - Botón de logout

2. **Tarjeta de Bienvenida:**
   - Avatar circular
   - Saludo personalizado con nombre del usuario
   - Gradiente naranja

3. **Cards de Métricas (4):**
   - **Stock Total:** Muestra total de huevos disponibles
   - **Vendido Hoy:** Total en soles + cantidad vendida
   - **Lotes Activos:** Cantidad de lotes en inventario
   - **Alertas:** Contador con color según criticidad

4. **Menú Principal:**
   - Inventario → `/lotes`
   - Ventas → `/ventas`
   - Alertas → `/alertas`
   - Reportes → `/reportes`

**Interacciones:**
- Pull to refresh para recargar datos
- Tap en cards para ver detalles
- Badge de alertas navega a pantalla de alertas
- Logout con confirmación

---

### **3. MAIN.DART - Configuración Principal**

**Inicialización:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Service Locator
  final serviceLocator = await ServiceLocator.getInstance();
  
  runApp(HuevifyApp(serviceLocator: serviceLocator));
}
```

**MultiProvider Setup:**
```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider(...)),
    ChangeNotifierProvider(create: (_) => LoteProvider(...)),
    ChangeNotifierProvider(create: (_) => VentaProvider(...)),
    ChangeNotifierProvider(create: (_) => AlertaProvider(...)),
  ],
  child: MaterialApp(...),
)
```

**Tema:**
- Color primario: `#FF9800` (Naranja)
- Cards con bordes redondeados (12px)
- Material Design 3 activado
- AppBar sin elevación

**Rutas:**
```dart
home: authProvider.isAuthenticated 
    ? DashboardScreen() 
    : LoginScreen(),
routes: {
  '/login': LoginScreen(),
  '/dashboard': DashboardScreen(),
}
```

---

## 📊 Flujo de Datos Completo

```
┌─────────────────────────────────────────────────┐
│          WIDGETS (UI)                           │
│  LoginScreen, DashboardScreen, etc.             │
└──────────────────┬──────────────────────────────┘
                   │ context.watch/read
                   ▼
┌─────────────────────────────────────────────────┐
│          PROVIDERS (ChangeNotifier)             │
│  - AuthProvider                                 │
│  - LoteProvider                                 │
│  - VentaProvider                                │
│  - AlertaProvider                               │
│                                                  │
│  Estado reactivo + Lógica de presentación       │
└──────────────┬──────────────────────────────────┘
               │ llama a
               ▼
┌─────────────────────────────────────────────────┐
│          USE CASES (Domain)                     │
│  LoginUseCase, CrearLoteUseCase, etc.           │
│  Validaciones de negocio                        │
└──────────────┬──────────────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────────────┐
│          REPOSITORIES (Data)                    │
│  AuthRepository, LoteRepository, etc.           │
└──────────────┬──────────────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────────────┐
│          API SERVICE + STORAGE                  │
│  Backend REST + Cache Local                     │
└─────────────────────────────────────────────────┘
```

---

## 🎨 Patrones de Diseño Utilizados

### **1. Provider Pattern (State Management)**
```dart
// Proveer
ChangeNotifierProvider(
  create: (_) => AuthProvider(...),
)

// Consumir (reactivo)
Consumer<AuthProvider>(
  builder: (context, authProvider, _) {
    return Text(authProvider.currentUser?.nombreCompleto ?? '');
  },
)

// Consumir (no reactivo)
final authProvider = context.read<AuthProvider>();
await authProvider.login(email, password);

// Watch (reactivo)
final loteProvider = context.watch<LoteProvider>();
Text('Stock: ${loteProvider.stockTotal}');
```

### **2. Separation of Concerns**
- **Widgets:** Solo UI, no lógica de negocio
- **Providers:** Estado + lógica de presentación
- **Use Cases:** Validaciones + orquestación
- **Repositories:** Acceso a datos

### **3. Dependency Injection**
```dart
// En main.dart
ChangeNotifierProvider(
  create: (_) => AuthProvider(
    LoginUseCase(serviceLocator.authRepository),
    LogoutUseCase(serviceLocator.authRepository),
    GetCurrentUserUseCase(serviceLocator.authRepository),
  ),
)
```

---

## ✅ Características Implementadas

**Gestión de Estado:**
- ✅ Provider para cada módulo (Auth, Lote, Venta, Alerta)
- ✅ Loading states
- ✅ Error handling
- ✅ Success messages
- ✅ Getters computados para métricas
- ✅ Notificaciones automáticas con `notifyListeners()`

**UI/UX:**
- ✅ Diseño moderno con Material Design 3
- ✅ Gradientes y sombras
- ✅ Animaciones de carga
- ✅ Pull to refresh
- ✅ Cards con métricas
- ✅ Badge de notificaciones
- ✅ Validaciones de formulario
- ✅ Mensajes de error/éxito

**Navegación:**
- ✅ Rutas con nombre
- ✅ Navegación basada en autenticación
- ✅ Push/pop entre pantallas

**Seguridad:**
- ✅ Validación de email
- ✅ Toggle de contraseña
- ✅ Sesión persistente
- ✅ Logout con limpieza de estado

---

## 📦 Dependencias Instaladas

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  intl: ^0.19.0                    # Formateo
  http: ^1.2.0                     # HTTP client
  shared_preferences: ^2.2.2       # Storage local
  provider: ^6.1.1                 # ✅ Gestión de estado
  go_router: ^14.0.0               # ✅ Navegación avanzada
```

---

## 🚀 Pantallas Pendientes (Próxima iteración)

### **Por implementar:**

1. **LotesScreen**
   - Lista de lotes con filtros
   - Botón FAB para crear lote
   - Dialog de crear/editar lote
   - Dialog de registrar merma
   - Indicadores visuales de caducidad

2. **VentasScreen**
   - Formulario de registro de venta
   - Lista de ventas del día
   - Selector de tipo (mayorista/minorista)
   - Cálculo automático de precio total
   - Validación de stock disponible

3. **AlertasScreen**
   - Lista de alertas con prioridades
   - Filtros por tipo (caducidad/stock)
   - Botón de marcar como atendida
   - Iconos y colores por prioridad
   - Swipe to dismiss

4. **ReportesScreen**
   - Gráficos de ventas (diario/semanal/mensual)
   - Top clientes
   - Productos más vendidos
   - Tendencias de stock
   - Exportar PDF

5. **ConfiguracionScreen**
   - Editar perfil de usuario
   - Configurar stock mínimo
   - Configurar días de alerta
   - Precios mayorista/minorista
   - Tema de la app

### **Widgets Reutilizables:**
- `LoteCard` - Card para mostrar lote
- `VentaCard` - Card para mostrar venta
- `AlertaCard` - Card para mostrar alerta
- `EmptyState` - Placeholder cuando no hay datos
- `LoadingOverlay` - Overlay de carga
- `ErrorDialog` - Dialog de error
- `SuccessSnackbar` - Snackbar de éxito
- `ConfirmDialog` - Dialog de confirmación

---

## 📊 Resumen de Implementación

| Componente | Cantidad | Estado |
|------------|----------|--------|
| **Providers** | 4 | ✅ Completados |
| **Pantallas** | 2 | ✅ Completadas (Login, Dashboard) |
| **Widgets** | 0 | ⏳ Pendientes |
| **Rutas** | 2 | ✅ Configuradas |
| **Dependencias** | 2 | ✅ Instaladas (provider, go_router) |

---

## 🎯 Próximos Pasos

1. **Crear pantallas restantes:**
   - LotesScreen
   - VentasScreen
   - AlertasScreen
   - ReportesScreen
   - ConfiguracionScreen

2. **Implementar widgets reutilizables**

3. **Agregar navegación completa con go_router**

4. **Implementar gráficos con fl_chart**

5. **Testing:**
   - Unit tests para providers
   - Widget tests para pantallas
   - Integration tests para flujos completos

---

**Fecha:** 3 de noviembre de 2025  
**Fase:** Opción E - Presentation Layer ⏳ EN PROGRESO  
**Progreso:** 30% completado (Foundation + 2 pantallas principales)
