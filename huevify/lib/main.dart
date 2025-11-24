import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core
import 'core/constants/constants.dart';

// Data
import 'data/service_locator.dart';

// Domain
import 'domain/usecases/usecases.dart';

// Presentation
import 'presentation/providers/providers.dart';
import 'presentation/screens/screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Service Locator
  final serviceLocator = await ServiceLocator.getInstance();

  runApp(HuevifyApp(serviceLocator: serviceLocator));
}

class HuevifyApp extends StatelessWidget {
  final ServiceLocator serviceLocator;

  const HuevifyApp({super.key, required this.serviceLocator});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            LoginUseCase(serviceLocator.authRepository),
            LogoutUseCase(serviceLocator.authRepository),
            GetCurrentUserUseCase(serviceLocator.authRepository),
          )..init(),
        ),

        // Lote Provider
        ChangeNotifierProvider(
          create: (_) => LoteProvider(
            GetLotesActivosUseCase(serviceLocator.loteRepository),
            CrearLoteUseCase(serviceLocator.loteRepository),
            RegistrarMermaUseCase(serviceLocator.loteRepository),
          ),
        ),

        // Venta Provider
        ChangeNotifierProvider(
          create: (_) => VentaProvider(
            RegistrarVentaUseCase(
              serviceLocator.ventaRepository,
              serviceLocator.loteRepository,
            ),
            GetVentasDiariasUseCase(serviceLocator.ventaRepository),
          ),
        ),

        // Alerta Provider
        ChangeNotifierProvider(
          create: (_) => AlertaProvider(
            GetAlertasPendientesUseCase(serviceLocator.alertaRepository),
            MarcarAlertaAtendidaUseCase(serviceLocator.alertaRepository),
          ),
        ),

        // Reporte Provider
        ChangeNotifierProvider(
          create: (_) => ReporteProvider(serviceLocator.reporteRepository),
        ),

        // Configuracion Provider
        ChangeNotifierProvider(
          create: (_) => ConfiguracionProvider(
            GetConfiguracionUseCase(serviceLocator.configuracionRepository),
            UpdateStockMinimoUseCase(serviceLocator.configuracionRepository),
          )..loadConfiguracion(),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp(
            title: 'Huevify',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primaryColor: AppColors.primary,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                primary: AppColors.primary,
              ),
              scaffoldBackgroundColor: AppColors.background,
              appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              useMaterial3: true,
            ),
            home: authProvider.isAuthenticated
                ? const DashboardScreen()
                : const LoginScreen(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/lotes': (context) => const LotesScreen(),
              '/ventas': (context) => const VentasScreen(),
              '/alertas': (context) => const AlertasScreen(),
              '/reportes': (context) => const ReportesScreen(),
              '/configuracion': (context) => const ConfiguracionScreen(),
            },
          );
        },
      ),
    );
  }
}
