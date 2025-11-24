# 🛠️ Constantes y Utilidades - Huevify

## 📦 Archivos Creados

### **Constantes (`lib/core/constants/`)**

#### 1. `api_constants.dart`
Configuración de endpoints y comunicación con la API REST.

**Características:**
- ✅ Base URL configurable (local/producción)
- ✅ Todos los endpoints organizados por módulo
- ✅ Timeouts configurables
- ✅ Headers HTTP estandarizados
- ✅ Códigos de estado HTTP
- ✅ Mensajes de error predefinidos

**Endpoints disponibles:**
- Autenticación: `/auth/login`, `/auth/register`, etc.
- Usuarios: `/usuarios`, `/usuarios/:id`
- Lotes: `/lotes`, `/lotes/activos`, `/lotes/por-caducar`
- Ventas: `/ventas`, `/ventas/diarias`, `/ventas/semanales`
- Alertas: `/alertas`, `/alertas/pendientes`
- Configuración: `/configuracion`
- Reportes: `/reportes/inventario`, `/reportes/ventas`

---

#### 2. `app_constants.dart`
Constantes generales de la aplicación.

**Contiene:**
- ✅ Roles de usuario (Administrador, Vendedor)
- ✅ Tipos de venta (Mayorista, Minorista)
- ✅ Orígenes de producto (Costa, Sierra, Selva)
- ✅ Tipos y prioridades de alertas
- ✅ Configuración por defecto
- ✅ Límites y validaciones
- ✅ Unidades de medida (huevo, jaba - 30 huevos/jaba)
- ✅ Formato de moneda (S/ - Soles)
- ✅ Keys de almacenamiento local
- ✅ Paginación y tiempos
- ✅ Mensajes estándar
- ✅ Patrones de validación
- ✅ Formatos de fecha

---

#### 3. `app_colors.dart`
Paleta de colores completa de la aplicación.

**Colores principales:**
- 🟠 **Primary:** `#FF9800` (Naranja - huevos)
- 🟢 **Secondary:** `#4CAF50` (Verde - frescura)
- 🟡 **Accent:** `#FFEB3B` (Amarillo - yema)

**Colores de estado:**
- ✅ Success, Warning, Error, Info

**Colores especiales:**
- 🔴🟡🟢 Prioridades (Alta, Media, Baja)
- 🌊⛰️🌳 Orígenes (Costa, Sierra, Selva)
- 💜💙 Tipos de venta (Mayorista, Minorista)

**Métodos útiles:**
- `getPriorityColor(String)` → Color según prioridad
- `getOrigenColor(String)` → Color según origen
- `getVentaColor(String)` → Color según tipo de venta
- `getStockColor(double)` → Color según % de stock
- `getCaducidadColor(int)` → Color según días a caducidad

---

### **Utilidades (`lib/core/utils/`)**

#### 1. `validators.dart`
Validaciones para formularios y datos de entrada.

**Validaciones disponibles:**
- ✅ **Email:** Formato correcto
- ✅ **Password:** Mínimo 6 caracteres, confirmación
- ✅ **Nombre:** 2-50 caracteres, solo letras
- ✅ **Cantidad:** Rango válido, stock disponible
- ✅ **Precio:** Decimal positivo, máximo 2 decimales
- ✅ **Fechas:** Validación de caducidad, ingreso
- ✅ **Dropdown:** Origen, tipo venta, rol
- ✅ **Números:** Enteros positivos, días de alerta
- ✅ **Custom:** Stock suficiente, lote no caducado

**Ejemplo de uso:**
```dart
Validators.validateEmail('user@example.com'); // null si es válido
Validators.validateCantidad('150', max: 200); // null si es válido
Validators.validateStockDisponible(50, 100); // null si hay suficiente
```

---

#### 2. `date_formatter.dart`
Formateo y manipulación de fechas.

**Características:**
- ✅ Formateo a diferentes estilos (corto, largo, completo)
- ✅ Parseo desde strings y API
- ✅ Cálculo de días entre fechas
- ✅ Validaciones de fechas (hoy, ayer, esta semana)
- ✅ Formato relativo ("Hoy", "Hace 3 días")
- ✅ Utilidades de fecha (primer/último día del mes/semana)

**Métodos principales:**
```dart
DateFormatter.formatShortDate(DateTime.now()); // "03/11/2025"
DateFormatter.formatRelative(fecha); // "Hace 3 días"
DateFormatter.formatDaysRemaining(5); // "En 5 días"
DateFormatter.daysUntil(fechaCaducidad); // 7
DateFormatter.isToday(fecha); // true/false
```

---

#### 3. `fifo_helper.dart`
⭐ **Lógica FIFO (First In, First Out) - CORE DEL SISTEMA**

**Funcionalidad principal:**
Gestiona el descuento automático de stock desde los lotes más antiguos.

**Métodos clave:**

1. **`ordenarPorFIFO(List<LoteModel>)`**
   - Ordena lotes por fecha de ingreso (más antiguo primero)

2. **`ordenarInteligente(List<LoteModel>, diasAlerta)`**
   - Prioriza lotes próximos a caducar
   - Luego ordena por FIFO

3. **`calcularDescuentoPorFIFO(lotes, cantidad)`**
   - Retorna `List<DescuentoLote>` indicando qué lotes afectar
   - Calcula cantidad a descontar de cada uno

4. **`validarStockDisponible(lotes, cantidad)`**
   - Verifica si hay suficiente stock total

**Clase `DescuentoLote`:**
```dart
DescuentoLote {
  int loteId;
  int cantidadDescontar;
  int cantidadAntes;
  int cantidadDespues;
  bool agotaLote;
}
```

**Ejemplo de uso:**
```dart
final descuentos = FifoHelper.calcularDescuentoPorFIFO(
  lotes: lotesActivos,
  cantidadAVender: 150,
);

// Resultado: [
//   DescuentoLote(loteId: 1, descontar: 100, antes: 100, despues: 0),
//   DescuentoLote(loteId: 2, descontar: 50, antes: 200, despues: 150),
// ]
```

---

#### 4. `formatters.dart`
Formateo de datos para visualización.

**Categorías:**

**Números:**
- `formatCantidad(1000)` → "1,000"
- `formatDecimal(1234.56)` → "1,234.56"

**Moneda:**
- `formatPrecio(100.50)` → "S/ 100.50"

**Porcentajes:**
- `formatPorcentaje(75.5)` → "75.5%"
- `calcularPorcentaje(25, 100)` → "25%"

**Texto:**
- `capitalize("costa")` → "Costa"
- `truncate("texto largo...", 10)` → "texto la..."

**Unidades:**
- `formatHuevosAJabas(60)` → "2 jabas"
- `formatConUnidad(90)` → "3 jabas"

**Etiquetas:**
- `formatRol("administrador")` → "Administrador"
- `formatPrioridad("alta")` → "🔴 Alta"
- `formatEstadoLote(activo, agotado, caducado)` → "🟢 Activo"

**Métricas:**
- `formatCompacto(1500)` → "1.5K"
- `formatVelocidadVenta(100, 7)` → "14.3/día"

---

## 📊 Resumen de Funcionalidades

| Archivo | Propósito | Elementos |
|---------|-----------|-----------|
| `api_constants.dart` | Endpoints API | 40+ endpoints |
| `app_constants.dart` | Constantes generales | 60+ constantes |
| `app_colors.dart` | Paleta de colores | 50+ colores + utilidades |
| `validators.dart` | Validaciones | 20+ validadores |
| `date_formatter.dart` | Fechas | 25+ métodos |
| `fifo_helper.dart` | Lógica FIFO | 10+ métodos CORE |
| `formatters.dart` | Formateo | 30+ formateadores |

---

## 🎯 Archivos Barrel (Exportación)

Para facilitar las importaciones, se crearon archivos "barrel":

```dart
// Importar todas las constantes
import 'package:huevify/core/constants/constants.dart';

// Importar todas las utilidades
import 'package:huevify/core/utils/utils.dart';

// Importar todo el core
import 'package:huevify/core/core.dart';

// Importar todos los modelos
import 'package:huevify/data/models/models.dart';
```

---

## ✅ Estado Actual

**Completado:**
- ✅ Estructura de carpetas (N-Capas)
- ✅ 5 Modelos de datos (User, Lote, Venta, Alerta, Configuración)
- ✅ 3 Archivos de constantes
- ✅ 4 Archivos de utilidades
- ✅ **Lógica FIFO implementada** 🎯
- ✅ Validaciones completas
- ✅ Formateo de datos
- ✅ Documentación completa

**Dependencias instaladas:**
- ✅ `intl: ^0.19.0` (formateo de fechas/números)

---

## 🚀 Próximos Pasos

1. ⏳ Implementar servicios de API REST
2. ⏳ Crear repositorios (acceso a datos)
3. ⏳ Implementar casos de uso (lógica de negocio)
4. ⏳ Diseñar pantallas de UI
5. ⏳ Integrar gestión de estado (Provider)

---

**Fecha:** 3 de noviembre de 2025  
**Fase:** Opción B - Constantes y Utilidades ✅ COMPLETADA
