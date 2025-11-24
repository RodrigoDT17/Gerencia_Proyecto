# 🎯 Capa de Dominio (Domain Layer) - Huevify

## 📦 Estructura Creada

```
lib/domain/
├── entities/              # Entidades del dominio (lógica de negocio)
│   ├── user_entity.dart
│   ├── lote_entity.dart
│   ├── venta_entity.dart
│   ├── alerta_entity.dart
│   ├── configuracion_entity.dart
│   └── entities.dart      # Barrel file
│
├── mappers/              # Conversores Model ↔ Entity
│   ├── user_mapper.dart
│   ├── lote_mapper.dart
│   ├── venta_mapper.dart
│   ├── alerta_mapper.dart
│   ├── configuracion_mapper.dart
│   └── mappers.dart       # Barrel file
│
├── usecases/             # Casos de uso (lógica de aplicación)
│   ├── auth/
│   │   ├── login_usecase.dart
│   │   ├── logout_usecase.dart
│   │   ├── get_current_user_usecase.dart
│   │   └── auth_usecases.dart
│   │
│   ├── lote/
│   │   ├── get_lotes_activos_usecase.dart
│   │   ├── crear_lote_usecase.dart
│   │   ├── registrar_merma_usecase.dart
│   │   └── lote_usecases.dart
│   │
│   ├── venta/
│   │   ├── registrar_venta_usecase.dart
│   │   ├── get_ventas_diarias_usecase.dart
│   │   └── venta_usecases.dart
│   │
│   ├── alerta/
│   │   ├── get_alertas_pendientes_usecase.dart
│   │   ├── marcar_alerta_atendida_usecase.dart
│   │   └── alerta_usecases.dart
│   │
│   ├── configuracion/
│   │   ├── get_configuracion_usecase.dart
│   │   ├── update_stock_minimo_usecase.dart
│   │   └── configuracion_usecases.dart
│   │
│   └── usecases.dart     # Barrel file
│
└── domain.dart           # Barrel file principal
```

---

## 🏛️ 1. ENTIDADES (Entities)

Las entidades representan los objetos del dominio con su lógica de negocio pura.

### **UserEntity**
Representa un usuario del sistema con permisos basados en rol.

**Propiedades principales:**
- `id`, `email`, `nombreCompleto`, `rol`, `activo`
- `fechaCreacion`, `ultimoAcceso`

**Lógica de negocio:**
```dart
bool get isAdmin => rol == 'administrador';
bool get isVendedor => rol == 'vendedor';
bool get canDeleteLotes => isAdmin;
bool get canAnularVentas => isAdmin;
bool get canModifyConfig => isAdmin;
bool get canViewReportes => true; // Todos
bool get canRegisterVentas => true; // Todos
```

**Uso:**
```dart
final user = UserEntity(
  email: 'admin@huevify.com',
  nombreCompleto: 'Juan Pérez',
  rol: 'administrador',
  fechaCreacion: DateTime.now(),
);

if (user.isAdmin) {
  print('Puede eliminar lotes: ${user.canDeleteLotes}');
}
```

---

### **LoteEntity**
Representa un lote de huevos con trazabilidad FIFO.

**Propiedades principales:**
- `id`, `fechaIngreso`, `cantidadInicial`, `cantidadActual`
- `fechaCaducidad`, `origen`, `proveedor`, `precioCompra`
- `mermas`, `activo`

**Lógica de negocio:**
```dart
int get stockDisponible => cantidadActual;
double get porcentajeConsumido;
double get porcentajeMermas;
int get diasHastaCaducidad;
bool get estaCaducado;
bool get proximoCaducar; // < 7 días
bool get tieneStock;
bool get disponibleVenta; // activo + stock + no caducado
double get prioridadFifo; // Para ordenamiento FIFO
bool puedeDescontar(int cantidad);
double? get valorTotal; // cantidad * precioCompra
```

**Uso:**
```dart
final lote = LoteEntity(
  fechaIngreso: DateTime.now(),
  cantidadInicial: 500,
  cantidadActual: 350,
  fechaCaducidad: DateTime.now().add(Duration(days: 10)),
  origen: 'Costa',
  fechaCreacion: DateTime.now(),
);

print('Stock: ${lote.stockDisponible}');
print('Días hasta caducidad: ${lote.diasHastaCaducidad}');
print('Próximo a caducar: ${lote.proximoCaducar}');
print('Puede descontar 100: ${lote.puedeDescontar(100)}');
```

---

### **VentaEntity**
Representa una transacción de venta.

**Propiedades principales:**
- `id`, `loteId`, `usuarioId`, `cantidad`
- `tipoVenta`, `precioUnitario`, `precioTotal`
- `cliente`, `observaciones`, `fechaVenta`
- `anulada`, `motivoAnulacion`, `fechaAnulacion`

**Lógica de negocio:**
```dart
bool get isMayorista => tipoVenta == 'mayorista';
bool get isMinorista => tipoVenta == 'minorista';
bool get isActiva => !anulada;
bool get puedeAnularse; // Solo del mismo día
double get precioUnitarioEfectivo; // 0 si anulada
double get totalEfectivo; // 0 si anulada
bool get esPrecioCoherente; // Validación
String get resumen;
bool get tieneCliente;
double get jabasVendidas; // cantidad / 30
```

**Uso:**
```dart
final venta = VentaEntity(
  loteId: 1,
  usuarioId: 1,
  cantidad: 150,
  tipoVenta: 'mayorista',
  precioUnitario: 0.50,
  precioTotal: 75.0,
  cliente: 'Bodega Central',
  fechaVenta: DateTime.now(),
  fechaCreacion: DateTime.now(),
);

print(venta.resumen); // "Mayorista - 150 huevos - S/ 75.00"
print('Jabas vendidas: ${venta.jabasVendidas}'); // 5.0
print('Puede anularse: ${venta.puedeAnularse}');
```

---

### **AlertaEntity**
Representa alertas del sistema.

**Propiedades principales:**
- `id`, `tipo`, `prioridad`, `mensaje`
- `loteId`, `atendida`, `fechaAtendida`

**Lógica de negocio:**
```dart
bool get isCaducidad => tipo == 'caducidad';
bool get isStockMinimo => tipo == 'stock_minimo';
bool get isAlta => prioridad == 'alta';
bool get isMedia => prioridad == 'media';
bool get isBaja => prioridad == 'baja';
bool get isPendiente => !atendida;
bool get tieneLote;
int get diasDesdeCreacion;
bool get esAntigua; // > 7 días sin atender
int get nivelUrgencia; // 1=alta, 2=media, 3=baja
String get icono; // ⏰, 📦, ⚠️
String get colorPrioridad; // red, orange, yellow
String get resumen;
```

**Uso:**
```dart
final alerta = AlertaEntity(
  tipo: 'caducidad',
  prioridad: 'alta',
  mensaje: 'Lote #5 caduca en 2 días',
  loteId: 5,
  fechaCreacion: DateTime.now(),
);

print('${alerta.icono} ${alerta.resumen}');
print('Nivel de urgencia: ${alerta.nivelUrgencia}');
print('Color: ${alerta.colorPrioridad}');
```

---

### **ConfiguracionEntity**
Representa la configuración del sistema.

**Propiedades principales:**
- `id`, `nombreEmpresa`, `stockMinimo`, `diasAlertaCaducidad`
- `precioMayorista`, `precioMinorista`
- `notificacionesEmail`, `emailNotificaciones`

**Lógica de negocio:**
```dart
bool get tieneNotificacionesActivas;
bool get tieneEmailConfigurado;
double get diferenciaPrecios;
double get porcentajeMargen;
bool get esStockMinimoValido; // 0 < x < 1000
bool get esDiasAlertaValido; // 1-30
bool get sonPreciosCoherentes; // minorista >= mayorista
bool get esConfiguracionValida;
String get resumenAlertas;
String get resumenPrecios;
double getPrecioParaTipo(String tipoVenta);
bool esBajoStockMinimo(int stockActual);
bool esProximoCaducar(DateTime fechaCaducidad);
```

**Uso:**
```dart
final config = ConfiguracionEntity(
  nombreEmpresa: 'Mister Huevo',
  stockMinimo: 100,
  diasAlertaCaducidad: 7,
  precioMayorista: 0.45,
  precioMinorista: 0.50,
  fechaActualizacion: DateTime.now(),
);

print(config.resumenAlertas);
print('Margen: ${config.porcentajeMargen.toStringAsFixed(2)}%');
print('Precio mayorista: S/ ${config.getPrecioParaTipo('mayorista')}');
```

---

## 🔄 2. MAPPERS

Los mappers convierten entre Models (Data Layer) y Entities (Domain Layer).

### **Patrón de uso:**

```dart
// Model → Entity
final userEntity = UserMapper.toEntity(userModel);
final loteEntity = LoteMapper.toEntity(loteModel);

// Entity → Model
final userModel = UserMapper.toModel(userEntity);
final loteModel = LoteMapper.toModel(loteEntity);

// Listas
final lotesEntities = LoteMapper.toEntityList(lotesModels);
final ventasModels = VentaMapper.toModelList(ventasEntities);
```

**Mappers disponibles:**
- ✅ `UserMapper` - Separa/combina nombre y apellido
- ✅ `LoteMapper` - Conversión 1:1
- ✅ `VentaMapper` - Conversión 1:1
- ✅ `AlertaMapper` - Conversión 1:1
- ✅ `ConfiguracionMapper` - Agrega valores por defecto para campos faltantes

---

## 💼 3. CASOS DE USO (Use Cases)

Los casos de uso encapsulan la lógica de aplicación.

### **Módulo: Autenticación**

#### **LoginUseCase**
```dart
final loginUseCase = LoginUseCase(authRepository);

final result = await loginUseCase.execute(
  email: 'admin@huevify.com',
  password: 'password123',
);

if (result.isSuccess) {
  print('Usuario: ${result.user!.nombreCompleto}');
  print('Token: ${result.token}');
} else {
  print('Error: ${result.error}');
}
```

**Validaciones:**
- ✅ Campos no vacíos
- ✅ Formato de email válido
- ✅ Conversión Model → Entity automática

---

#### **LogoutUseCase**
```dart
final logoutUseCase = LogoutUseCase(authRepository);
final success = await logoutUseCase.execute();
```

---

#### **GetCurrentUserUseCase**
```dart
final getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);
final user = await getCurrentUserUseCase.execute();

if (user != null) {
  print('Usuario actual: ${user.nombreCompleto}');
}
```

---

### **Módulo: Lotes**

#### **GetLotesActivosUseCase**
```dart
final getLotesActivosUseCase = GetLotesActivosUseCase(loteRepository);
final lotes = await getLotesActivosUseCase.execute();

for (final lote in lotes) {
  print('Lote #${lote.id}: ${lote.stockDisponible} huevos');
}
```

---

#### **CrearLoteUseCase**
```dart
final crearLoteUseCase = CrearLoteUseCase(loteRepository);

final result = await crearLoteUseCase.execute(
  fechaIngreso: DateTime.now(),
  cantidadInicial: 500,
  fechaCaducidad: DateTime.now().add(Duration(days: 15)),
  origen: 'Costa',
  proveedor: 'Granja San Juan',
  precioCompra: 0.40,
);

if (result.isSuccess) {
  print('Lote creado: ${result.lote!.id}');
} else {
  print('Error: ${result.error}');
}
```

**Validaciones:**
- ✅ Cantidad > 0
- ✅ Fecha caducidad no en el pasado
- ✅ Origen válido (Costa, Sierra, Selva)

---

#### **RegistrarMermaUseCase**
```dart
final registrarMermaUseCase = RegistrarMermaUseCase(loteRepository);

final result = await registrarMermaUseCase.execute(
  loteId: 5,
  cantidad: 10,
  motivo: 'Rotura durante transporte',
);

if (result.isSuccess) {
  print('Merma registrada correctamente');
}
```

**Validaciones:**
- ✅ Cantidad > 0

---

### **Módulo: Ventas**

#### **RegistrarVentaUseCase**
```dart
final registrarVentaUseCase = RegistrarVentaUseCase(
  ventaRepository,
  loteRepository,
);

final result = await registrarVentaUseCase.execute(
  loteId: 1,
  usuarioId: currentUser.id!,
  cantidad: 150,
  tipoVenta: 'mayorista',
  precioUnitario: 0.50,
  cliente: 'Bodega Central',
);

if (result.isSuccess) {
  print('Venta registrada: S/ ${result.venta!.precioTotal}');
} else {
  print('Error: ${result.error}');
}
```

**Validaciones:**
- ✅ Cantidad > 0
- ✅ Tipo de venta válido (mayorista/minorista)
- ✅ Precio unitario > 0
- ✅ **Verifica stock disponible antes de registrar**

**Nota:** El backend aplicará FIFO automáticamente.

---

#### **GetVentasDiariasUseCase**
```dart
final getVentasDiariasUseCase = GetVentasDiariasUseCase(ventaRepository);
final ventas = await getVentasDiariasUseCase.execute();

double total = ventas.fold(0.0, (sum, v) => sum + v.totalEfectivo);
print('Total vendido hoy: S/ ${total.toStringAsFixed(2)}');
```

---

### **Módulo: Alertas**

#### **GetAlertasPendientesUseCase**
```dart
final getAlertasPendientesUseCase = GetAlertasPendientesUseCase(
  alertaRepository,
);

final alertas = await getAlertasPendientesUseCase.execute();

for (final alerta in alertas) {
  print('${alerta.icono} [${alerta.prioridad.toUpperCase()}] ${alerta.mensaje}');
}
```

**Características:**
- ✅ Retorna solo alertas pendientes
- ✅ Ordenadas por prioridad (alta → media → baja)

---

#### **MarcarAlertaAtendidaUseCase**
```dart
final marcarAlertaAtendidaUseCase = MarcarAlertaAtendidaUseCase(
  alertaRepository,
);

final success = await marcarAlertaAtendidaUseCase.execute(alertaId);
if (success) {
  print('Alerta marcada como atendida');
}
```

---

### **Módulo: Configuración**

#### **GetConfiguracionUseCase**
```dart
final getConfiguracionUseCase = GetConfiguracionUseCase(
  configuracionRepository,
);

final config = await getConfiguracionUseCase.execute();
if (config != null) {
  print(config.resumenAlertas);
  print(config.resumenPrecios);
}
```

---

#### **UpdateStockMinimoUseCase**
```dart
final updateStockMinimoUseCase = UpdateStockMinimoUseCase(
  configuracionRepository,
);

final result = await updateStockMinimoUseCase.execute(150);

if (result.isSuccess) {
  print('Stock mínimo actualizado');
} else {
  print('Error: ${result.error}');
}
```

**Validaciones:**
- ✅ Stock mínimo > 0
- ✅ Stock mínimo <= 1000

---

## 📊 Resumen de Implementación

| Componente | Cantidad | Descripción |
|------------|----------|-------------|
| **Entidades** | 5 | User, Lote, Venta, Alerta, Configuración |
| **Mappers** | 5 | Conversores Model ↔ Entity |
| **Casos de Uso** | 12 | Lógica de aplicación encapsulada |
| **Módulos** | 5 | Auth, Lote, Venta, Alerta, Configuración |
| **Barrel Files** | 9 | Para importaciones limpias |

---

## 🎯 Ventajas de la Arquitectura

### **Separación de Responsabilidades:**
- ✅ **Entities:** Lógica de negocio pura (getters, validaciones)
- ✅ **Mappers:** Transformación de datos entre capas
- ✅ **Use Cases:** Lógica de aplicación (validaciones + llamadas a repos)

### **Testabilidad:**
- ✅ Entidades sin dependencias externas
- ✅ Use cases inyectan repositorios (fácil mocking)
- ✅ Lógica de negocio aislada y verificable

### **Escalabilidad:**
- ✅ Fácil agregar nuevos casos de uso
- ✅ Entities reutilizables en toda la app
- ✅ Mappers mantienen compatibilidad entre capas

### **Mantenibilidad:**
- ✅ Cambios en Models no afectan Entities
- ✅ Lógica de negocio centralizada en Entities
- ✅ Use cases documentan flujos de la app

---

## 🔄 Flujo de Datos Completo

```
┌─────────────────────────────────────────────────┐
│          PRESENTACIÓN (UI)                      │
│  Widgets, Screens, Controllers                  │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│          CASOS DE USO                           │
│  - LoginUseCase                                 │
│  - CrearLoteUseCase                             │
│  - RegistrarVentaUseCase                        │
│                                                  │
│  Validaciones + Lógica de aplicación            │
└──────────────┬────────────────┬─────────────────┘
               │                │
               ▼                ▼
    ┌─────────────────┐  ┌──────────────────┐
    │   ENTITIES      │  │   MAPPERS        │
    │   (Domain)      │  │   (Model↔Entity) │
    └────────┬────────┘  └────────┬─────────┘
             │                     │
             ▼                     ▼
┌─────────────────────────────────────────────────┐
│          REPOSITORIOS (Data)                    │
│  AuthRepository, LoteRepository, etc.           │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│          API SERVICE + STORAGE                  │
│  Backend REST + Cache Local                     │
└─────────────────────────────────────────────────┘
```

---

## ✅ Características Implementadas

**Lógica de Negocio:**
- ✅ Permisos basados en roles (UserEntity)
- ✅ Cálculos FIFO automáticos (LoteEntity)
- ✅ Validación de precios coherentes (VentaEntity)
- ✅ Priorización de alertas (AlertaEntity)
- ✅ Validación de configuración (ConfiguracionEntity)

**Validaciones:**
- ✅ Emails válidos (LoginUseCase)
- ✅ Cantidades positivas (todos los use cases)
- ✅ Fechas coherentes (CrearLoteUseCase)
- ✅ Stock suficiente (RegistrarVentaUseCase)
- ✅ Rangos válidos (UpdateStockMinimoUseCase)

**Conversión de Datos:**
- ✅ Mappers bidireccionales Model ↔ Entity
- ✅ Manejo de campos faltantes con defaults
- ✅ Conversión de listas completas

---

## 🚀 Próximos Pasos

1. ⏳ **Presentación:** Crear pantallas y widgets
2. ⏳ **Estado:** Implementar Provider/Riverpod
3. ⏳ **Testing:** Unit tests para entities y use cases
4. ⏳ **Integración:** Conectar UI con casos de uso

---

**Fecha:** 3 de noviembre de 2025  
**Fase:** Opción D - Domain Layer ✅ COMPLETADA  
**Total archivos creados:** 30+ archivos (5 entities + 5 mappers + 12 use cases + barrels)
