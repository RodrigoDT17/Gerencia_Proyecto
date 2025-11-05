import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../../domain/entities/entities.dart';

class AlertasScreen extends StatefulWidget {
  const AlertasScreen({super.key});

  @override
  State<AlertasScreen> createState() => _AlertasScreenState();
}

class _AlertasScreenState extends State<AlertasScreen> {
  String _filtro = 'todas'; // todas, altas, medias, bajas

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertaProvider>().loadAlertasPendientes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas del Sistema'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_alt),
            onSelected: (value) => setState(() => _filtro = value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'todas',
                child: Text('Todas las alertas'),
              ),
              const PopupMenuItem(
                value: 'altas',
                child: Text('Prioridad Alta'),
              ),
              const PopupMenuItem(
                value: 'medias',
                child: Text('Prioridad Media'),
              ),
              const PopupMenuItem(
                value: 'bajas',
                child: Text('Prioridad Baja'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AlertaProvider>().loadAlertasPendientes();
            },
          ),
        ],
      ),
      body: Consumer<AlertaProvider>(
        builder: (context, alertaProvider, _) {
          if (alertaProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final alertas = _obtenerAlertasFiltradas(alertaProvider);

          return Column(
            children: [
              _buildResumenAlertas(alertaProvider),
              if (alertas.isEmpty)
                Expanded(child: _buildEmptyState())
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await alertaProvider.loadAlertasPendientes();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: alertas.length,
                      itemBuilder: (context, index) {
                        return _buildAlertaCard(alertas[index], context);
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  List<AlertaEntity> _obtenerAlertasFiltradas(AlertaProvider provider) {
    switch (_filtro) {
      case 'altas':
        return provider.alertasAltas;
      case 'medias':
        return provider.alertasMedias;
      case 'bajas':
        return provider.alertasBajas;
      default:
        return provider.alertas;
    }
  }

  Widget _buildResumenAlertas(AlertaProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: provider.hayCriticas
              ? [Colors.red.shade700, Colors.red.shade500]
              : [Colors.orange.shade700, Colors.orange.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (provider.hayCriticas ? Colors.red : Colors.orange)
                .withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                provider.hayCriticas ? Icons.warning : Icons.info,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 8),
              Text(
                provider.hayCriticas
                    ? '¡Alertas Críticas!'
                    : 'Alertas Pendientes',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPrioridadChip(
                'Alta',
                provider.alertasAltas.length,
                Colors.red.shade900,
              ),
              _buildPrioridadChip(
                'Media',
                provider.alertasMedias.length,
                Colors.orange.shade900,
              ),
              _buildPrioridadChip(
                'Baja',
                provider.alertasBajas.length,
                Colors.yellow.shade900,
              ),
            ],
          ),
          if (provider.alertasCaducidad.isNotEmpty ||
              provider.alertasStockMinimo.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white54, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTipoAlertaInfo(
                  'Caducidad',
                  provider.alertasCaducidad.length,
                  Icons.event_busy,
                ),
                _buildTipoAlertaInfo(
                  'Stock Bajo',
                  provider.alertasStockMinimo.length,
                  Icons.inventory_2,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPrioridadChip(String label, int cantidad, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
      ),
      child: Column(
        children: [
          Text(
            '$cantidad',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipoAlertaInfo(String label, int cantidad, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Text(
          '$label: $cantidad',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAlertaCard(AlertaEntity alerta, BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final prioridadConfig = _getPrioridadConfig(alerta.prioridad);

    return Dismissible(
      key: Key('alerta_${alerta.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Marcar Atendida',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await _confirmarMarcarAtendida(context, alerta);
      },
      onDismissed: (direction) async {
        final alertaProvider = context.read<AlertaProvider>();
        final success = await alertaProvider.marcarAtendida(alerta.id!);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                success
                    ? 'Alerta marcada como atendida'
                    : 'Error al marcar alerta',
              ),
              backgroundColor: success ? Colors.green : Colors.red,
            ),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: alerta.prioridad == 'alta' ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: alerta.prioridad == 'alta'
              ? BorderSide(color: prioridadConfig['color'] as Color, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _mostrarDetallesAlerta(context, alerta),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (prioridadConfig['color'] as Color).withOpacity(
                          0.1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        prioridadConfig['icon'] as IconData,
                        color: prioridadConfig['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: prioridadConfig['color'] as Color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  alerta.prioridad.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTipoColor(
                                    alerta.tipo,
                                  ).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _getTipoColor(alerta.tipo),
                                  ),
                                ),
                                child: Text(
                                  _getTipoLabel(alerta.tipo),
                                  style: TextStyle(
                                    color: _getTipoColor(alerta.tipo),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dateFormat.format(alerta.fechaCreacion),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  alerta.mensaje,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (alerta.loteId != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2,
                          size: 14,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Lote #${alerta.loteId}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final confirm = await _confirmarMarcarAtendida(
                          context,
                          alerta,
                        );
                        if (confirm == true && context.mounted) {
                          final alertaProvider = context.read<AlertaProvider>();
                          final success = await alertaProvider.marcarAtendida(
                            alerta.id!,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Alerta atendida'
                                      : 'Error al marcar alerta',
                                ),
                                backgroundColor: success
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Marcar Atendida'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getPrioridadConfig(String prioridad) {
    switch (prioridad) {
      case 'alta':
        return {'color': Colors.red.shade700, 'icon': Icons.error};
      case 'media':
        return {'color': Colors.orange.shade700, 'icon': Icons.warning};
      case 'baja':
        return {'color': Colors.yellow.shade700, 'icon': Icons.info};
      default:
        return {'color': Colors.grey.shade700, 'icon': Icons.notifications};
    }
  }

  Color _getTipoColor(String tipo) {
    switch (tipo) {
      case 'caducidad':
        return Colors.red.shade700;
      case 'stock_minimo':
        return Colors.orange.shade700;
      case 'sistema':
        return Colors.blue.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _getTipoLabel(String tipo) {
    switch (tipo) {
      case 'caducidad':
        return 'Caducidad';
      case 'stock_minimo':
        return 'Stock Bajo';
      case 'sistema':
        return 'Sistema';
      default:
        return tipo;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: Colors.green.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '¡Todo en orden!',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No hay alertas pendientes',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmarMarcarAtendida(
    BuildContext context,
    AlertaEntity alerta,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marcar como Atendida'),
        content: Text(
          '¿Confirmas que la alerta "${alerta.mensaje}" ha sido atendida?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDetallesAlerta(BuildContext context, AlertaEntity alerta) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getPrioridadConfig(alerta.prioridad)['icon'] as IconData,
              color: _getPrioridadConfig(alerta.prioridad)['color'] as Color,
            ),
            const SizedBox(width: 8),
            const Expanded(child: Text('Detalle de Alerta')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Prioridad:', alerta.prioridad.toUpperCase()),
              _buildDetailRow('Tipo:', _getTipoLabel(alerta.tipo)),
              const Divider(height: 24),
              _buildDetailRow('Mensaje:', alerta.mensaje),
              const Divider(height: 24),
              _buildDetailRow(
                'Generada:',
                dateFormat.format(alerta.fechaCreacion),
              ),
              if (alerta.loteId != null)
                _buildDetailRow('Lote:', '#${alerta.loteId}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          Consumer<AlertaProvider>(
            builder: (context, alertaProvider, _) => FilledButton.icon(
              onPressed: alertaProvider.isLoading
                  ? null
                  : () async {
                      final success = await alertaProvider.marcarAtendida(
                        alerta.id!,
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Alerta atendida'
                                  : 'Error al marcar alerta',
                            ),
                            backgroundColor: success
                                ? Colors.green
                                : Colors.red,
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.check),
              label: const Text('Marcar Atendida'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
