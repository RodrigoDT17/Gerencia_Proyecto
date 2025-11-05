/// Constantes generales de la aplicación
class AppConstants {
  // ========== INFORMACIÓN DE LA APP ==========
  static const String appName = 'Huevify';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Gestión Avícola Inteligente';

  // ========== ROLES DE USUARIO ==========
  static const String rolAdministrador = 'administrador';
  static const String rolVendedor = 'vendedor';

  static const List<String> rolesValidos = [rolAdministrador, rolVendedor];

  // ========== TIPOS DE VENTA ==========
  static const String ventaMayorista = 'mayorista';
  static const String ventaMinorista = 'minorista';

  static const List<String> tiposVentaValidos = [
    ventaMayorista,
    ventaMinorista,
  ];

  // ========== ORÍGENES DE PRODUCTO ==========
  static const String origenCosta = 'Costa';
  static const String origenSierra = 'Sierra';
  static const String origenSelva = 'Selva';

  static const List<String> origenesValidos = [
    origenCosta,
    origenSierra,
    origenSelva,
  ];

  // ========== TIPOS DE ALERTA ==========
  static const String alertaCaducidad = 'caducidad';
  static const String alertaStockMinimo = 'stock_minimo';

  static const List<String> tiposAlertaValidos = [
    alertaCaducidad,
    alertaStockMinimo,
  ];

  // ========== PRIORIDADES DE ALERTA ==========
  static const String prioridadBaja = 'baja';
  static const String prioridadMedia = 'media';
  static const String prioridadAlta = 'alta';

  static const List<String> prioridadesValidas = [
    prioridadBaja,
    prioridadMedia,
    prioridadAlta,
  ];

  // ========== CONFIGURACIÓN POR DEFECTO ==========
  static const int stockMinimoDefault = 100; // 100 huevos
  static const int diasAlertaCaducidadDefault = 7; // 7 días
  static const String nombreEmpresaDefault = 'Mi Empresa';

  // ========== LÍMITES Y VALIDACIONES ==========
  static const int cantidadMaximaLote = 100000; // 100,000 huevos
  static const int cantidadMinimaLote = 1;
  static const int diasMaximosCaducidad = 365; // 1 año
  static const int diasMinimosCaducidad = 1;

  // ========== UNIDADES DE MEDIDA ==========
  static const String unidadHuevo = 'huevo';
  static const String unidadJaba = 'jaba';
  static const int huevosPorJaba = 30; // Estándar en Perú

  // ========== FORMATO DE MONEDA ==========
  static const String monedaSimbolo = 'S/';
  static const String monedaNombre = 'Soles';
  static const String monedaCodigo = 'PEN';

  // ========== ALMACENAMIENTO LOCAL ==========
  static const String keyToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserRol = 'user_rol';
  static const String keyConfiguracion = 'configuracion';
  static const String keyUltimaActualizacion = 'ultima_actualizacion';

  // ========== PAGINACIÓN ==========
  static const int itemsPorPagina = 20;
  static const int itemsPorPaginaLotes = 15;
  static const int itemsPorPaginaVentas = 20;

  // ========== TIEMPOS ==========
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration snackbarDuration = Duration(seconds: 3);
  static const Duration autoRefreshInterval = Duration(minutes: 5);

  // ========== MENSAJES ==========
  static const String msgOperacionExitosa = 'Operación realizada exitosamente';
  static const String msgErrorGeneral = 'Ocurrió un error. Intente nuevamente';
  static const String msgSinConexion = 'Sin conexión a internet';
  static const String msgCamposRequeridos =
      'Complete todos los campos requeridos';
  static const String msgStockInsuficiente =
      'Stock insuficiente para esta venta';
  static const String msgLoteCaducado = 'Este lote ya ha caducado';
  static const String msgPermisosDenegados =
      'No tiene permisos para esta acción';

  // ========== VALIDACIONES DE EMAIL ==========
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

  // ========== FORMATO DE FECHAS ==========
  static const String formatoFechaCorta = 'dd/MM/yyyy';
  static const String formatoFechaLarga = 'dd/MM/yyyy HH:mm';
  static const String formatoFechaCompleta = 'EEEE, dd MMMM yyyy';
  static const String formatoHora = 'HH:mm';

  // ========== ANIMACIONES ==========
  static const Duration animacionRapida = Duration(milliseconds: 200);
  static const Duration animacionNormal = Duration(milliseconds: 300);
  static const Duration animacionLenta = Duration(milliseconds: 500);
}
