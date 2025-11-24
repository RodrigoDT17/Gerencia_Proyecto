import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../widgets/grafico_ventas.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  @override
  void initState() {
    super.initState();
    print('🔵 ReportesScreen initState');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🔵 ReportesScreen cargando reporte inicial');
      _loadReporte();
    });
  }

  Future<void> _loadReporte() async {
    try {
      print('📊 Cargando reporte...');
      await Future.wait([
        context.read<ReporteProvider>().cargarReporte(),
        context.read<LoteProvider>().loadLotes(),
        context.read<AlertaProvider>().loadAlertasPendientes(),
      ]);
      print('✅ Reporte cargado exitosamente');
    } catch (e) {
      print('❌ Error al cargar reporte: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: const Text('Reportes y Estadísticas'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReporte),
        ],
      ),
      body: Consumer<ReporteProvider>(
        builder: (context, reporteProvider, _) {
          if (reporteProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando reportes...'),
                ],
              ),
            );
          }

          if (reporteProvider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error al cargar reportes',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reporteProvider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                      onPressed: _loadReporte,
                    ),
                  ],
                ),
              ),
            );
          }

          final reporte = reporteProvider.reporteActual;
          if (reporte == null) {
            return const Center(child: Text('No hay datos disponibles'));
          }

          return _buildContent(reporte);
        },
      ),
    );
  }

  Widget _buildContent(reporte) {
    return RefreshIndicator(
      onRefresh: _loadReporte,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Selector de período
              _buildPeriodSelector(),
              const SizedBox(height: 16),

              // Card de ventas con comparación
              _buildVentasCard(reporte),
              const SizedBox(height: 16),

              // Gráfico de ventas
              _buildGraficoCard(reporte),
              const SizedBox(height: 16),

              // Estado del inventario
              _buildInventarioCard(),
              const SizedBox(height: 16),

              // Alertas del sistema
              _buildAlertasCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Consumer<ReporteProvider>(
      builder: (context, reporteProvider, _) {
        final periodoSeleccionado = reporteProvider.periodoSeleccionado;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: 12),
                const Text(
                  'Período:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'hoy',
                        label: Text('Hoy'),
                        icon: Icon(Icons.today, size: 16),
                      ),
                      ButtonSegment(
                        value: 'semana',
                        label: Text('Semana'),
                        icon: Icon(Icons.date_range, size: 16),
                      ),
                      ButtonSegment(
                        value: 'mes',
                        label: Text('Mes'),
                        icon: Icon(Icons.calendar_month, size: 16),
                      ),
                    ],
                    selected: {periodoSeleccionado},
                    onSelectionChanged: (Set<String> selection) {
                      reporteProvider.cambiarPeriodo(selection.first);
                    },
                    style: ButtonStyle(
                      padding: MaterialStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVentasCard(reporte) {
    final estadisticas = reporte.estadisticasActuales;
    final comparacion = reporte.comparacion;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shopping_cart, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  _getPeriodoTitle(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            _buildVentaRow(
              'Total Vendido',
              'S/ ${estadisticas.totalIngresos.toStringAsFixed(2)}',
              comparacion.cambioIngresos,
              Icons.attach_money,
            ),
            const SizedBox(height: 12),
            _buildVentaRow(
              'Ganancia Total',
              'S/ ${estadisticas.totalGanancia.toStringAsFixed(2)}',
              comparacion.cambioGanancia,
              Icons.trending_up,
            ),
            const SizedBox(height: 12),
            _buildVentaRow(
              'Cantidad Vendida',
              '${estadisticas.totalJabas} jabas',
              comparacion.cambioJabas,
              Icons.inventory,
            ),
            const SizedBox(height: 12),
            _buildVentaRow(
              'Número de Ventas',
              '${estadisticas.totalVentas} ventas',
              comparacion.cambioVentas,
              Icons.receipt_long,
            ),
            if (estadisticas.precioPromedio > 0) ...[
              const SizedBox(height: 12),
              _buildInfoRow(
                'Precio Promedio',
                'S/ ${estadisticas.precioPromedio.toStringAsFixed(2)}',
                Icons.trending_up,
                Colors.purple,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVentaRow(
    String label,
    String value,
    double cambio,
    IconData icon,
  ) {
    final bool esPositivo = cambio >= 0;
    final Color color = esPositivo ? Colors.green : Colors.red;
    final IconData trendIcon = esPositivo
        ? Icons.trending_up
        : Icons.trending_down;

    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(trendIcon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                '${cambio.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGraficoCard(reporte) {
    final ventasDiarias = reporte.ventasDiarias;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Tendencia de Ventas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _getRangoFechas(reporte),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            GraficoVentas(ventasDiarias: ventasDiarias),
          ],
        ),
      ),
    );
  }

  Widget _buildInventarioCard() {
    return Consumer<LoteProvider>(
      builder: (context, loteProvider, _) {
        final lotes = loteProvider.lotes;
        final stockTotal = lotes.fold<int>(
          0,
          (sum, lote) => sum + lote.cantidadActual,
        );
        final lotesActivos = lotes.length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.inventory_2, color: Colors.orange),
                    SizedBox(width: 8),
                    Text(
                      'Estado del Inventario',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildInfoRow(
                  'Stock Total',
                  '$stockTotal huevos',
                  Icons.egg,
                  Colors.orange,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Lotes Activos',
                  '$lotesActivos lotes',
                  Icons.layers,
                  Colors.orange,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAlertasCard() {
    return Consumer<AlertaProvider>(
      builder: (context, alertaProvider, _) {
        final alertas = alertaProvider.alertas;
        final alertasPendientes = alertas.length;
        final alertasCaducidad = alertas
            .where((a) => a.tipo == 'caducidad')
            .length;
        final alertasStockBajo = alertas
            .where((a) => a.tipo == 'stock_bajo')
            .length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red),
                    SizedBox(width: 8),
                    Text(
                      'Alertas del Sistema',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildInfoRow(
                  'Alertas Pendientes',
                  '$alertasPendientes alertas',
                  Icons.notification_important,
                  alertasPendientes > 0 ? Colors.red : Colors.green,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Alertas de Caducidad',
                  '$alertasCaducidad alertas',
                  Icons.access_time,
                  alertasCaducidad > 0 ? Colors.orange : Colors.grey,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  'Alertas de Stock Bajo',
                  '$alertasStockBajo alertas',
                  Icons.trending_down,
                  alertasStockBajo > 0 ? Colors.orange : Colors.grey,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPeriodoTitle() {
    final provider = context.read<ReporteProvider>();
    switch (provider.periodoSeleccionado) {
      case 'semana':
        return 'Ventas de la Semana';
      case 'mes':
        return 'Ventas del Mes';
      default:
        return 'Ventas del Día';
    }
  }

  String _getRangoFechas(reporte) {
    final inicio = DateTime.parse(reporte.fechaInicio);
    final fin = DateTime.parse(reporte.fechaFin);
    final formatoFecha = DateFormat('dd/MM/yyyy');

    if (inicio == fin) {
      return formatoFecha.format(inicio);
    } else {
      return '${formatoFecha.format(inicio)} - ${formatoFecha.format(fin)}';
    }
  }
}
