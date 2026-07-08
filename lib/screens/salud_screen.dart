import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SaludScreen extends StatelessWidget {
  final double ingresos;
  final double gastos;
  final Map<String, double> categorias;
  final Color Function(String) obtenerColor;

  const SaludScreen({
    super.key,
    required this.ingresos,
    required this.gastos,
    required this.categorias,
    required this.obtenerColor,
  });

  @override
  Widget build(BuildContext context) {
    double ahorro = ingresos - gastos;
    double ratioGasto = ingresos > 0 ? (gastos / ingresos) : 0;
    double porcentajeAhorro = ingresos > 0 ? (ahorro / ingresos * 100) : 0;

    String nivelSalud;
    Color colorSalud;
    IconData iconoSalud;

    if (ratioGasto <= 0.5) {
      nivelSalud = "Excelente";
      colorSalud = Colors.green;
      iconoSalud = Icons.sentiment_very_satisfied;
    } else if (ratioGasto <= 0.8) {
      nivelSalud = "Estable";
      colorSalud = Colors.lightGreen;
      iconoSalud = Icons.sentiment_satisfied;
    } else if (ratioGasto <= 0.95) {
      nivelSalud = "Límite / Alerta";
      colorSalud = Colors.orange;
      iconoSalud = Icons.warning_amber_rounded;
    } else {
      nivelSalud = "Crítico";
      colorSalud = Colors.redAccent;
      iconoSalud = Icons.sentiment_very_dissatisfied;
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "Análisis de Salud Real",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            _cardMetrica(
              "Ahorro Real",
              "${porcentajeAhorro.toStringAsFixed(1)}%",
              Icons.auto_graph,
              colorSalud,
            ),
            _cardMetrica(
              "Balance",
              "\$${ahorro.toStringAsFixed(0)}",
              Icons.account_balance_wallet,
              Colors.purple,
            ),
            _cardMetrica(
              "Gastos Totales",
              "\$${gastos.toStringAsFixed(0)}",
              Icons.shopping_bag,
              Colors.orange,
            ),
            _cardMetrica("Nivel Salud", nivelSalud, iconoSalud, colorSalud),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          "Distribución de Gastos",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        _graficaCircular(),
      ],
    );
  }

  Widget _cardMetrica(String t, String v, IconData i, Color c) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(i, color: c),
        const Spacer(),
        Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(
          v,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  Widget _graficaCircular() {
    if (categorias.isEmpty) return const Center(child: Text("Sin datos"));
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: categorias.entries
                  .map(
                    (e) => PieChartSectionData(
                      value: e.value,
                      title: e.value.toStringAsFixed(0),
                      color: obtenerColor(e.key),
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 15,
          runSpacing: 10,
          children: categorias.keys
              .map(
                (cat) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: obtenerColor(cat),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(cat, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
