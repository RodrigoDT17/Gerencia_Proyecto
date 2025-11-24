import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    print('🔵 ReportesScreen initState');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🔵 ReportesScreen addPostFrameCallback');
      _loadData();
    });
  }

  Future<void> _loadData() async {
    print('📊 Cargando datos de reportes...');

    try {
      if (!mounted) {
        print('⚠️ Widget no montado, cancelando carga');
        return;
      }

      setState(() {
        _isLoading = true;
        _error = null;
      });

      await Future.wait([
        context.read<VentaProvider>().loadVentasDiarias(),
        context.read<LoteProvider>().loadLotes(),
        context.read<AlertaProvider>().loadAlertasPendientes(),
      ]);

      print('✅ Datos de reportes cargados exitosamente');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Error al cargar datos de reportes: $e');
      print('   StackTrace: $stackTrace');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 ReportesScreen build - isLoading: $_isLoading, error: $_error');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: const Text('Reportes y Estadísticas'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Cargando reportes...',
                    style: TextStyle(fontSize: 16, color: Colors.black),
                  ),
                ],
              ),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Error al cargar reportes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header estático
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics,
                      color: Colors.blue.shade700,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Dashboard de Reportes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Ventas
            const Text(
              'Ventas del Día',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Consumer<VentaProvider>(
              builder: (context, ventaProvider, _) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          'Total Vendido',
                          'S/ ${ventaProvider.totalVendidoHoy.toStringAsFixed(2)}',
                          Icons.attach_money,
                          Colors.green,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          'Cantidad Vendida',
                          '${ventaProvider.cantidadVendidaHoy} huevos',
                          Icons.shopping_cart,
                          Colors.blue,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Inventario
            const Text(
              'Estado del Inventario',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Consumer<LoteProvider>(
              builder: (context, loteProvider, _) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          'Stock Total',
                          '${loteProvider.stockTotal} huevos',
                          Icons.inventory,
                          Colors.blue,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          'Lotes Activos',
                          '${loteProvider.lotes.length}',
                          Icons.widgets,
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Alertas
            const Text(
              'Alertas del Sistema',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Consumer<AlertaProvider>(
              builder: (context, alertaProvider, _) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          'Alertas Pendientes',
                          '${alertaProvider.totalAlertasPendientes}',
                          Icons.warning,
                          Colors.amber,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          'Alertas de Caducidad',
                          '${alertaProvider.alertasCaducidad.length}',
                          Icons.event_busy,
                          Colors.red,
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          'Alertas de Stock Bajo',
                          '${alertaProvider.alertasStockMinimo.length}',
                          Icons.inventory_2,
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
