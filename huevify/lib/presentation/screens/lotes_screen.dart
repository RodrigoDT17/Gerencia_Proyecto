import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../../domain/entities/entities.dart';

class LotesScreen extends StatefulWidget {
  const LotesScreen({super.key});

  @override
  State<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends State<LotesScreen> {
  String _filtro = 'fifo'; // Por defecto FIFO para priorizar salida

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoteProvider>().loadLotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Lotes'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) => setState(() => _filtro = value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'fifo',
                child: Text('Recomendado (FIFO)'),
              ),
              const PopupMenuItem(
                value: 'todos',
                child: Text('Todos (Por ID)'),
              ),
              const PopupMenuItem(
                value: 'proximos',
                child: Text('Próximos a caducar'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<LoteProvider>(
        builder: (context, loteProvider, _) {
          if (loteProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final lotes = _obtenerLotesFiltrados(loteProvider);

          if (lotes.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await loteProvider.loadLotes();
            },
            child: Column(
              children: [
                _buildStockSummary(loteProvider),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: lotes.length,
                    itemBuilder: (context, index) {
                      return _buildLoteCard(lotes[index], context);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogCrearLote(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Lote'),
      ),
    );
  }

  List<LoteEntity> _obtenerLotesFiltrados(LoteProvider provider) {
    switch (_filtro) {
      case 'fifo':
        return provider.lotesFifo;
      case 'proximos':
        return provider.lotesProximosCaducar;
      default:
        return provider.lotes;
    }
  }

  Widget _buildStockSummary(LoteProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade700, Colors.orange.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
            'Stock Total',
            '${provider.stockTotal}',
            Icons.inventory_2,
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.5)),
          _buildSummaryItem(
            'Lotes Activos',
            '${provider.lotes.length}',
            Icons.widgets,
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.5)),
          _buildSummaryItem(
            'Por Caducar',
            '${provider.lotesProximosCaducar.length}',
            Icons.warning_amber,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildLoteCard(LoteEntity lote, BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final diasRestantes = lote.fechaCaducidad.difference(DateTime.now()).inDays;
    final urgente = diasRestantes <= 3;
    final proximo = diasRestantes <= 7 && diasRestantes > 3;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: urgente ? 8 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: urgente
            ? BorderSide(color: Colors.red.shade700, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _mostrarDetallesLote(context, lote),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lote #${lote.id}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Origen: ${lote.origen}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: urgente
                              ? Colors.red.shade100
                              : proximo
                              ? Colors.orange.shade100
                              : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              urgente
                                  ? Icons.error
                                  : proximo
                                  ? Icons.warning
                                  : Icons.check_circle,
                              size: 16,
                              color: urgente
                                  ? Colors.red.shade700
                                  : proximo
                                  ? Colors.orange.shade700
                                  : Colors.green.shade700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$diasRestantes días',
                              style: TextStyle(
                                color: urgente
                                    ? Colors.red.shade700
                                    : proximo
                                    ? Colors.orange.shade700
                                    : Colors.green.shade700,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(lote.fechaCaducidad),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildLoteInfo(
                      'Stock Actual',
                      '${lote.cantidadActual}',
                      Icons.inventory,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildLoteInfo(
                      'Inicial',
                      '${lote.cantidadInicial}',
                      Icons.shopping_cart,
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildLoteInfo(
                      'Vendidos',
                      '${lote.cantidadInicial - lote.cantidadActual - lote.mermas}',
                      Icons.trending_up,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildLoteInfo(
                      'Merma',
                      '${lote.mermas}',
                      Icons.trending_down,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _mostrarDialogMerma(context, lote),
                    icon: const Icon(Icons.remove_circle_outline, size: 18),
                    label: const Text('Registrar Merma'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoteInfo(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay lotes registrados',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea tu primer lote de huevos',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _mostrarDetallesLote(BuildContext context, LoteEntity lote) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lote #${lote.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Origen:', lote.origen),
              _buildDetailRow(
                'Fecha Ingreso:',
                dateFormat.format(lote.fechaIngreso),
              ),
              _buildDetailRow(
                'Fecha Caducidad:',
                dateFormat.format(lote.fechaCaducidad),
              ),
              const Divider(height: 24),
              _buildDetailRow('Cantidad Inicial:', '${lote.cantidadInicial}'),
              _buildDetailRow('Stock Actual:', '${lote.cantidadActual}'),
              _buildDetailRow(
                'Cantidad Vendida:',
                '${lote.cantidadInicial - lote.cantidadActual - lote.mermas}',
              ),
              _buildDetailRow('Merma:', '${lote.mermas}'),
              const Divider(height: 24),
              _buildDetailRow(
                'Estado:',
                lote.fechaCaducidad.isBefore(DateTime.now())
                    ? 'Caducado'
                    : 'Activo',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _mostrarDialogCrearLote(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final cantidadController = TextEditingController();
    final origenController = TextEditingController(text: 'Costa');
    DateTime fechaCaducidad = DateTime.now().add(const Duration(days: 15));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Nuevo Lote'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: cantidadController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad de huevos',
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese la cantidad';
                    }
                    final cantidad = int.tryParse(value);
                    if (cantidad == null || cantidad <= 0) {
                      return 'Cantidad inválida';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: origenController.text,
                  decoration: const InputDecoration(
                    labelText: 'Origen',
                    prefixIcon: Icon(Icons.place),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Costa', child: Text('Costa')),
                    DropdownMenuItem(value: 'Sierra', child: Text('Sierra')),
                    DropdownMenuItem(value: 'Selva', child: Text('Selva')),
                  ],
                  onChanged: (value) {
                    if (value != null) origenController.text = value;
                  },
                ),
                const SizedBox(height: 16),
                StatefulBuilder(
                  builder: (context, setState) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Fecha de Caducidad'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(fechaCaducidad),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.edit),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: fechaCaducidad,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (date != null) {
                        setState(() => fechaCaducidad = date);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          Consumer<LoteProvider>(
            builder: (context, loteProvider, _) => FilledButton(
              onPressed: loteProvider.isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        final success = await loteProvider.crearLote(
                          fechaIngreso: DateTime.now(),
                          cantidadInicial: int.parse(cantidadController.text),
                          fechaCaducidad: fechaCaducidad,
                          origen: origenController.text,
                        );

                        if (success && context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Lote creado exitosamente'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                loteProvider.errorMessage ??
                                    'Error al crear lote',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: loteProvider.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear'),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogMerma(BuildContext context, LoteEntity lote) {
    final formKey = GlobalKey<FormState>();
    final cantidadController = TextEditingController();
    final motivoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Registrar Merma - Lote #${lote.id}'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Stock actual: ${lote.cantidadActual} huevos',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: cantidadController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad de merma',
                    prefixIcon: Icon(Icons.remove_circle),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese la cantidad';
                    }
                    final cantidad = int.tryParse(value);
                    if (cantidad == null || cantidad <= 0) {
                      return 'Cantidad inválida';
                    }
                    if (cantidad > lote.cantidadActual) {
                      return 'Supera el stock disponible';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: motivoController,
                  decoration: const InputDecoration(
                    labelText: 'Motivo',
                    prefixIcon: Icon(Icons.description),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingrese el motivo';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          Consumer<LoteProvider>(
            builder: (context, loteProvider, _) => FilledButton(
              onPressed: loteProvider.isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        final success = await loteProvider.registrarMerma(
                          loteId: lote.id!,
                          cantidad: int.parse(cantidadController.text),
                          motivo: motivoController.text,
                        );

                        if (success && context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Merma registrada'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                loteProvider.errorMessage ??
                                    'Error al registrar merma',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              child: loteProvider.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Registrar'),
            ),
          ),
        ],
      ),
    );
  }
}
