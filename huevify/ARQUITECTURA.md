# 🏗️ Arquitectura de Huevify

## 📁 Estructura de Carpetas (N-Capas)

```
lib/
├── main.dart                    # Punto de entrada de la aplicación
├── core/                        # Núcleo compartido
│   ├── constants/              # Constantes globales
│   │   ├── api_constants.dart  # URLs, endpoints
│   │   ├── app_constants.dart  # Configuraciones generales
│   │   └── colors.dart         # Paleta de colores
│   └── utils/                  # Utilidades y helpers
│       ├── date_formatter.dart # Formateo de fechas
│       ├── validators.dart     # Validaciones
│       └── fifo_helper.dart    # Lógica FIFO
│
├── data/                        # CAPA DE DATOS
│   ├── models/                 # Modelos de datos (DTOs)
│   │   ├── user_model.dart
│   │   ├── lote_model.dart
│   │   ├── venta_model.dart
│   │   ├── alerta_model.dart
│   │   └── configuracion_model.dart
│   ├── repositories/           # Implementación de repositorios
│   │   ├── auth_repository.dart
│   │   ├── lote_repository.dart
│   │   ├── venta_repository.dart
│   │   └── configuracion_repository.dart
│   └── services/               # Servicios de API
│       ├── api_service.dart    # Cliente HTTP base
│       └── storage_service.dart # Almacenamiento local
│
├── domain/                      # CAPA DE DOMINIO (Lógica de Negocio)
│   ├── entities/               # Entidades de negocio
│   │   ├── user_entity.dart
│   │   ├── lote_entity.dart
│   │   └── venta_entity.dart
│   └── usecases/               # Casos de uso
│       ├── auth/
│       │   ├── login_usecase.dart
│       │   └── logout_usecase.dart
│       ├── lotes/
│       │   ├── crear_lote_usecase.dart
│       │   ├── listar_lotes_usecase.dart
│       │   └── aplicar_fifo_usecase.dart
│       └── ventas/
│           ├── registrar_venta_usecase.dart
│           └── listar_ventas_usecase.dart
│
└── presentation/                # CAPA DE PRESENTACIÓN
    ├── screens/                # Pantallas principales
    │   ├── auth/
    │   │   ├── login_screen.dart
    │   │   └── register_screen.dart
    │   ├── dashboard/
    │   │   └── dashboard_screen.dart
    │   ├── inventario/
    │   │   ├── lotes_list_screen.dart
    │   │   ├── crear_lote_screen.dart
    │   │   └── detalle_lote_screen.dart
    │   ├── ventas/
    │   │   ├── ventas_list_screen.dart
    │   │   └── registrar_venta_screen.dart
    │   ├── alertas/
    │   │   └── alertas_screen.dart
    │   ├── reportes/
    │   │   └── reportes_screen.dart
    │   └── configuracion/
    │       └── configuracion_screen.dart
    ├── widgets/                # Widgets reutilizables
    │   ├── common/
    │   │   ├── custom_button.dart
    │   │   ├── custom_text_field.dart
    │   │   └── loading_indicator.dart
    │   ├── lote_card.dart
    │   ├── venta_item.dart
    │   └── alerta_badge.dart
    └── providers/              # Gestión de estado (Provider/Riverpod)
        ├── auth_provider.dart
        ├── lote_provider.dart
        ├── venta_provider.dart
        └── alerta_provider.dart
```

---

## 🗂️ Modelos de Datos Principales

### 1️⃣ **User (Usuario)**
```dart
{
  "id": int,
  "nombre": String,
  "apellido": String,
  "email": String,
  "rol": String,              // "administrador" o "vendedor"
  "activo": bool,
  "fechaCreacion": DateTime,
  "token": String?            // Token de sesión
}
```

**Roles:**
- `administrador`: Acceso total (CRUD lotes, ventas, usuarios, configuración)
- `vendedor`: Solo registro de ventas y consulta de inventario

---

### 2️⃣ **Lote**
```dart
{
  "id": int,
  "fechaIngreso": DateTime,
  "cantidadInicial": int,     // Cantidad original de huevos/jabas
  "cantidadActual": int,      // Stock disponible en tiempo real
  "fechaCaducidad": DateTime,
  "origen": String,           // "Costa", "Sierra", "Selva"
  "proveedor": String?,       // Opcional
  "precioCompra": double?,    // Opcional para cálculo de rentabilidad
  "activo": bool,             // false si está agotado o eliminado
  "mermas": int,              // Pérdidas registradas manualmente
  "fechaCreacion": DateTime
}
```

**Reglas:**
- `cantidadActual` se descuenta automáticamente al vender (FIFO)
- `activo = false` cuando `cantidadActual == 0` o es eliminado
- Alertas se generan si `fechaCaducidad` está próxima

---

### 3️⃣ **Venta**
```dart
{
  "id": int,
  "loteId": int,              // Referencia al lote del cual se vendió
  "usuarioId": int,           // Vendedor que registró la venta
  "cantidad": int,            // Cantidad vendida
  "tipoVenta": String,        // "mayorista" o "minorista"
  "precioUnitario": double,
  "precioTotal": double,
  "cliente": String?,         // Opcional
  "fechaVenta": DateTime,
  "anulada": bool,            // Para anular ventas (solo admin)
  "fechaCreacion": DateTime
}
```

**Reglas:**
- Al registrar venta, se valida stock disponible
- Se descuenta del lote más antiguo (FIFO)
- Solo administrador puede anular (`anulada = true`)

---

### 4️⃣ **Alerta**
```dart
{
  "id": int,
  "tipo": String,             // "caducidad", "stock_minimo"
  "loteId": int?,             // null si es alerta de stock general
  "mensaje": String,
  "prioridad": String,        // "baja", "media", "alta"
  "atendida": bool,
  "fechaCreacion": DateTime,
  "fechaAtendida": DateTime?
}
```

**Tipos de alertas:**
- `caducidad`: Lote próximo a vencer (días configurables)
- `stock_minimo`: Stock total por debajo del mínimo configurado

---

### 5️⃣ **Configuracion**
```dart
{
  "id": int,
  "nombreEmpresa": String,
  "stockMinimo": int,         // Umbral para alerta de stock bajo
  "diasAlertaCaducidad": int, // Días antes de caducidad para alertar
  "fechaActualizacion": DateTime
}
```

---

## 🔄 Flujo de Datos (N-Capas)

```
┌─────────────────────────────────────────────────────────┐
│                    PRESENTACIÓN                         │
│  (Screens, Widgets, Providers)                          │
│  • Usuario interactúa con la UI                         │
│  • Llama a casos de uso                                 │
└─────────────────┬───────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────┐
│                     DOMINIO                             │
│  (UseCases, Entities)                                   │
│  • Lógica de negocio pura                               │
│  • Validaciones, reglas FIFO                            │
└─────────────────┬───────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────┐
│                      DATOS                              │
│  (Repositories, Services, Models)                       │
│  • Comunicación con API REST                            │
│  • Persistencia local (caché)                           │
│  • Transformación de datos (JSON ↔ Modelos)            │
└─────────────────┬───────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────┐
│                  API REST (Backend)                     │
│  • MySQL Database                                       │
│  • Endpoints CRUD                                       │
└─────────────────────────────────────────────────────────┘
```

---

## 🎯 Próximos Pasos

1. ✅ Estructura de carpetas creada
2. ⏳ Crear modelos de datos en `data/models/`
3. ⏳ Implementar casos de uso principales
4. ⏳ Diseñar pantallas de UI
5. ⏳ Integrar gestión de estado (Provider)
6. ⏳ Conectar con API REST

---

**Fecha de creación:** 2 de noviembre de 2025
