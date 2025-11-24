import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../../domain/entities/entities.dart';

class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VentaProvider>().loadVentasDiarias();
      context.read<LoteProvider>().loadLotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Ventas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Recargar ventas y lotes
              context.read<VentaProvider>().loadVentasDiarias();
              context.read<LoteProvider>().loadLotes();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildResumenDiario(),
          const Divider(height: 1),
          Expanded(child: _buildListaVentas()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogNuevaVenta(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nueva Venta'),
      ),
    );
  }

  Widget _buildResumenDiario() {
    return Consumer<VentaProvider>(
      builder: (context, ventaProvider, _) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade700, Colors.green.shade500],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Ventas de Hoy',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetricItem(
                    'Total Vendido',
                    'S/ ${ventaProvider.totalVendidoHoy.toStringAsFixed(2)}',
                    Icons.attach_money,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  _buildMetricItem(
                    'Cantidad',
                    '${ventaProvider.cantidadVendidaHoy}',
                    Icons.shopping_basket,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  _buildMetricItem(
                    'Transacciones',
                    '${ventaProvider.ventas.length}',
                    Icons.receipt_long,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildTipoVentaChip(
                    'Mayorista',
                    ventaProvider.ventasMayoristas.length,
                    Colors.blue,
                  ),
                  _buildTipoVentaChip(
                    'Minorista',
                    ventaProvider.ventasMinoristas.length,
                    Colors.purple,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildTipoVentaChip(String label, int cantidad, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: $cantidad',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListaVentas() {
    return Consumer<VentaProvider>(
      builder: (context, ventaProvider, _) {
        if (ventaProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (ventaProvider.ventas.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            await ventaProvider.loadVentasDiarias();
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ventaProvider.ventas.length,
            itemBuilder: (context, index) {
              return _buildVentaCard(ventaProvider.ventas[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildVentaCard(VentaEntity venta) {
    final timeFormat = DateFormat('HH:mm');
    final esMayorista = venta.tipoVenta == 'mayorista';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: esMayorista
                                  ? Colors.blue.shade100
                                  : Colors.purple.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              esMayorista ? 'MAYORISTA' : 'MINORISTA',
                              style: TextStyle(
                                color: esMayorista
                                    ? Colors.blue.shade700
                                    : Colors.purple.shade700,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            timeFormat.format(venta.fechaVenta),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (venta.cliente != null && venta.cliente!.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              venta.cliente!,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'S/ ${venta.precioTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                    Text(
                      '${venta.cantidad} huevos',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shopping_cart,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${venta.cantidad} × S/ ${venta.precioUnitario.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Text(
                    'Lote #${venta.loteId}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.point_of_sale_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay ventas registradas hoy',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registra tu primera venta del día',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogNuevaVenta(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final cantidadController = TextEditingController();
    final precioController = TextEditingController();
    final clienteController = TextEditingController();
    String tipoVenta = 'minorista';
    LoteEntity? loteSeleccionado;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Calcular precio sugerido según tipo
          final precioSugerido = tipoVenta == 'mayorista' ? 0.45 : 0.60;
          if (precioController.text.isEmpty) {
            precioController.text = precioSugerido.toStringAsFixed(2);
          }

          return AlertDialog(
            title: const Text('Registrar Nueva Venta'),
            contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0), // Más padding horizontal
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Diálogo más ancho
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9, // 90% del ancho de pantalla
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Selector de tipo de venta
                    const Text(
                      'Tipo de Venta',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'minorista',
                          label: Text('Minorista'),
                          icon: Icon(Icons.person),
                        ),
                        ButtonSegment(
                          value: 'mayorista',
                          label: Text('Mayorista'),
                          icon: Icon(Icons.business),
                        ),
                      ],
                      selected: {tipoVenta},
                      onSelectionChanged: (Set<String> newSelection) {
                        setState(() {
                          tipoVenta = newSelection.first;
                          precioController.text =
                              (tipoVenta == 'mayorista' ? 0.45 : 0.60)
                                  .toStringAsFixed(2);
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Selector de lote
                    Consumer<LoteProvider>(
                      builder: (context, loteProvider, _) {
                        final lotesDisponibles = loteProvider.lotesFifo
                            .where((l) => l.tieneStock)
                            .toList();

                        // Preseleccionar el primer lote (FIFO) si no hay selección
                        if (loteSeleccionado == null &&
                            lotesDisponibles.isNotEmpty) {
                          // Usamos addPostFrameCallback para evitar error de setState durante build
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setState(() {
                              loteSeleccionado = lotesDisponibles.first;
                            });
                          });
                        }

                        final esLotePrioritario =
                            loteSeleccionado == null ||
                            (lotesDisponibles.isNotEmpty &&
                                loteSeleccionado!.id ==
                                    lotesDisponibles.first.id);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownButtonFormField<LoteEntity>(
                              value: loteSeleccionado,
                              decoration: InputDecoration(
                                labelText: 'Lote (FIFO)',
                                prefixIcon: const Icon(Icons.inventory),
                                border: const OutlineInputBorder(),
                                helperText: esLotePrioritario
                                    ? 'Lote recomendado por antigüedad (FIFO)'
                                    : null,
                                helperStyle: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              items: lotesDisponibles.map((lote) {
                                final diasRestantes = lote.diasHastaCaducidad;
                                final esElMasAntiguo =
                                    lotesDisponibles.isNotEmpty &&
                                        lote.id == lotesDisponibles.first.id;
                                
                                return DropdownMenuItem(
                                  value: lote,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Lote #${lote.id} ${esElMasAntiguo ? '(PRIORITARIO)' : ''}',
                                        style: TextStyle(
                                          fontWeight: esElMasAntiguo
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Stock: ${lote.cantidadActual}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: diasRestantes <= 3
                                              ? Colors.red
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (lote) {
                                setState(() => loteSeleccionado = lote);
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Selecciona un lote';
                                }
                                return null;
                              },
                            ),
                            if (!esLotePrioritario)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.orange.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.orange.shade800,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Advertencia: No estás respetando el orden FIFO. Deberías vender el lote más antiguo primero.',
                                          style: TextStyle(
                                            color: Colors.orange.shade900,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cantidad
                    TextFormField(
                      controller: cantidadController,
                      decoration: InputDecoration(
                        labelText: 'Cantidad de huevos',
                        prefixIcon: const Icon(Icons.numbers),
                        border: const OutlineInputBorder(),
                        helperText: loteSeleccionado != null
                            ? 'Disponible: ${loteSeleccionado!.cantidadActual}'
                            : null,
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
                        if (loteSeleccionado != null &&
                            cantidad > loteSeleccionado!.cantidadActual) {
                          return 'Supera el stock disponible';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        // Recalcular total
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),

                    // Precio unitario
                    TextFormField(
                      controller: precioController,
                      decoration: InputDecoration(
                        labelText: 'Precio por huevo',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: const OutlineInputBorder(),
                        helperText:
                            'Sugerido: S/ ${precioSugerido.toStringAsFixed(2)}',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingrese el precio';
                        }
                        final precio = double.tryParse(value);
                        if (precio == null || precio <= 0) {
                          return 'Precio inválido';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        // Recalcular total
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cliente (opcional)
                    TextFormField(
                      controller: clienteController,
                      decoration: const InputDecoration(
                        labelText: 'Cliente (opcional)',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Total calculado
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total a cobrar:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'S/ ${_calcularTotal(cantidadController.text, precioController.text)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ), // Cierre de SizedBox
            ), // Cierre de content
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              Consumer2<VentaProvider, AuthProvider>(
                builder: (context, ventaProvider, authProvider, _) =>
                    FilledButton.icon(
                      onPressed: ventaProvider.isLoading
                          ? null
                          : () async {
                              if (formKey.currentState!.validate()) {
                                final success = await ventaProvider
                                    .registrarVenta(
                                      loteId: loteSeleccionado!.id!,
                                      usuarioId: authProvider.currentUser!.id!,
                                      cantidad: int.parse(
                                        cantidadController.text,
                                      ),
                                      tipoVenta: tipoVenta,
                                      precioUnitario: double.parse(
                                        precioController.text,
                                      ),
                                      cliente: clienteController.text.isNotEmpty
                                          ? clienteController.text
                                          : null,
                                    );

                                if (success && context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Venta registrada exitosamente',
                                      ),
                                      backgroundColor: Colors.green,
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                  // Recargar lotes para actualizar stock
                                  context.read<LoteProvider>().loadLotes();
                                  // Recargar ventas para mostrar la nueva venta
                                  context
                                      .read<VentaProvider>()
                                      .loadVentasDiarias();
                                } else if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ventaProvider.errorMessage ??
                                            'Error al registrar venta',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                      icon: ventaProvider.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('Registrar Venta'),
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _calcularTotal(String cantidadStr, String precioStr) {
    final cantidad = int.tryParse(cantidadStr) ?? 0;
    final precio = double.tryParse(precioStr) ?? 0;
    return (cantidad * precio).toStringAsFixed(2);
  }
}
