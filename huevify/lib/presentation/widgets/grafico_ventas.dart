import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../domain/models/reporte_periodo.dart';

class GraficoVentas extends StatelessWidget {
  final List<VentaDiaria> ventasDiarias;

  const GraficoVentas({super.key, required this.ventasDiarias});

  @override
  Widget build(BuildContext context) {
    if (ventasDiarias.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(
          child: Text(
            'No hay datos para mostrar',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SizedBox(
      height: 250,
      child: Padding(
        padding: const EdgeInsets.only(right: 16, top: 16),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 100,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.grey.withOpacity(0.2),
                  strokeWidth: 1,
                );
              },
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < ventasDiarias.length) {
                      final fecha = DateTime.parse(ventasDiarias[index].fecha);
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          DateFormat('dd/MM').format(fecha),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  interval: 100,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      'S/ ${value.toInt()}',
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border(
                bottom: BorderSide(color: Colors.grey.withOpacity(0.2)),
                left: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
            ),
            minX: 0,
            maxX: (ventasDiarias.length - 1).toDouble(),
            minY: 0,
            maxY: _calcularMaxY(),
            lineBarsData: [
              LineChartBarData(
                spots: _generarSpots(),
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: Colors.white,
                      strokeWidth: 2,
                      strokeColor: Colors.blue,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: Colors.blue.withOpacity(0.1),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((spot) {
                    final index = spot.x.toInt();
                    final venta = ventasDiarias[index];
                    final fecha = DateTime.parse(venta.fecha);
                    return LineTooltipItem(
                      '${DateFormat('dd/MM').format(fecha)}\n',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(
                          text:
                              'S/ ${venta.totalIngresos.toStringAsFixed(2)}\n',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        TextSpan(
                          text: '${venta.totalJabas} jabas',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<FlSpot> _generarSpots() {
    return List.generate(
      ventasDiarias.length,
      (index) => FlSpot(index.toDouble(), ventasDiarias[index].totalIngresos),
    );
  }

  double _calcularMaxY() {
    if (ventasDiarias.isEmpty) return 500;

    final maxIngresos = ventasDiarias
        .map((v) => v.totalIngresos)
        .reduce((a, b) => a > b ? a : b);

    // Redondear hacia arriba al siguiente múltiplo de 100
    return ((maxIngresos / 100).ceil() * 100).toDouble() + 100;
  }
}
