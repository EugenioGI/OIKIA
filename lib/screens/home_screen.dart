import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Importación de tus nuevos archivos
import 'salud_screen.dart';
import 'historial_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int miIndice = 0;
  final String uid =
      FirebaseAuth.instance.currentUser?.uid ?? "usuario_desconocido";
  final String? userName = FirebaseAuth.instance.currentUser?.displayName;

  // --- CONFIGURACIÓN DE COLORES ---
  final Map<String, Color> coloresCategorias = {
    'Comida': Colors.orangeAccent,
    'Transporte': Colors.purpleAccent,
    'Hogar': Colors.blueAccent,
    'Salud': Colors.redAccent,
    'Entretenimiento': Colors.pinkAccent,
    'Otros': Colors.grey,
  };

  Color obtenerColor(String cat) {
    return coloresCategorias[cat] ??
        Colors.primaries[cat.length % Colors.primaries.length];
  }

  final Color azulFondo = const Color(0xFFD1E4FF);
  final Color verdeIngreso = const Color(0xFF00C853);
  final Color naranjaGasto = const Color(0xFFFF8A65);
  final Color azulReportes = const Color(0xFF448AFF);

  // Variables para el rango de fechas de reportes
  DateTime fechaInicio = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime fechaFin = DateTime.now();

  // --- 1. LÓGICA DE EXPORTACIÓN PDF ---
  Future<void> _exportarPDF(
    double total,
    Map<String, double> desglose,
    List<QueryDocumentSnapshot> docs,
    String tituloPeriodo,
  ) async {
    final pdf = pw.Document();
    final image = await imageFromAssetBundle('assets/welcome_image.png');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "REPORTE MENSUAL",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.Text(
                      "Wallet by Oikia",
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Container(height: 60, width: 60, child: pw.Image(image)),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(thickness: 2, color: PdfColors.blue900),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Periodo: $tituloPeriodo",
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.red50,
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Text(
                    "Total Gastado: \$${total.toStringAsFixed(2)}",
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                      color: PdfColors.red900,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              "RESUMEN POR CATEGORÍA",
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              border: null,
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue800,
              ),
              data: <List<String>>[
                ['Categoría', 'Monto Total'],
                ...desglose.entries.map(
                  (e) => [e.key, "\$${e.value.toStringAsFixed(2)}"],
                ),
              ],
            ),
            pw.SizedBox(height: 40),
            pw.Text(
              "DETALLE DE MOVIMIENTOS",
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              data: <List<String>>[
                ['Concepto', 'Categoría', 'Monto'],
                ...docs.where((d) => (d.data() as Map)['tipo'] == 'gasto').map((
                  doc,
                ) {
                  final data = doc.data() as Map<String, dynamic>;
                  return [
                    data['concepto'] ?? 'Sin nombre',
                    data['categoria'] ?? 'Otros',
                    "\$${data['monto']}",
                  ];
                }),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // --- 2. LÓGICA DE FIREBASE ---
  // --- 2. LÓGICA DE FIREBASE ---
  Future<void> _registrarMovimiento({
    required String concepto,
    required double monto,
    required String categoria,
    required String tipo,
    required DateTime fecha,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection('movimientos')
          .add({
            'concepto': concepto.isEmpty ? "Sin nombre" : concepto,
            'monto': monto,
            'categoria': categoria,
            'tipo': tipo,
            'fecha': fecha,
          });

      // Mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${tipo[0].toUpperCase()}${tipo.substring(1)} realizado exitosamente",
            ),
            backgroundColor: tipo == 'ingreso' ? verdeIngreso : naranjaGasto,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al registrar el movimiento")),
        );
      }
    }
  }

  // --- 3. MODALES Y FORMULARIOS ---
  void _modalGenerarReporte() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _headerModalReporte(fechaInicio),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        "${fechaInicio.day}/${fechaInicio.month}/${fechaInicio.year}",
                      ),
                      onPressed: () async {
                        final pick = await showDatePicker(
                          context: context,
                          initialDate: fechaInicio,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (pick != null)
                          setModalState(() => fechaInicio = pick);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        "${fechaFin.day}/${fechaFin.month}/${fechaFin.year}",
                      ),
                      onPressed: () async {
                        final pick = await showDatePicker(
                          context: context,
                          initialDate: fechaFin,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (pick != null) setModalState(() => fechaFin = pick);
                      },
                    ),
                  ),
                ],
              ),
              const Divider(height: 30),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('usuarios')
                      .doc(uid)
                      .collection('movimientos')
                      .where('fecha', isGreaterThanOrEqualTo: fechaInicio)
                      .where(
                        'fecha',
                        isLessThanOrEqualTo: fechaFin.add(
                          const Duration(days: 1),
                        ),
                      )
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData)
                      return const Center(child: CircularProgressIndicator());

                    double totalG = 0;
                    Map<String, double> desglose = {};
                    for (var doc in snapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      if (data['tipo'] == 'gasto') {
                        double m = (data['monto'] as num).toDouble();
                        totalG += m;
                        desglose[data['categoria']] =
                            (desglose[data['categoria']] ?? 0) + m;
                      }
                    }

                    return Column(
                      children: [
                        _cardInformativa(
                          "Gastos en el periodo",
                          "\$${totalG.toStringAsFixed(2)}",
                          Icons.insights,
                          azulReportes,
                        ),
                        const Spacer(),
                        _btnAccion(
                          "Descargar Reporte PDF",
                          azulReportes,
                          () => _exportarPDF(
                            totalG,
                            desglose,
                            snapshot.data!.docs,
                            "Personalizado",
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _abrirFormulario(String tipo) {
    final TextEditingController cCtrl = TextEditingController();
    final TextEditingController mCtrl = TextEditingController();
    String catSel = tipo == 'ingreso' ? 'Salario' : 'Comida';
    List<String> opciones = tipo == 'ingreso'
        ? ['Salario', 'Freelance', 'Venta', 'Otros']
        : [
            'Comida',
            'Transporte',
            'Hogar',
            'Salud',
            'Entretenimiento',
            'Otros',
          ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _headerModalInput(tipo),
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    _campoInput("Concepto", "Ej: Renta", cCtrl),
                    _campoInput("Monto", "0.00", mCtrl, esNum: true),
                    _campoDropdown(
                      "Categoría",
                      catSel,
                      opciones,
                      (val) => setModalState(() => catSel = val!),
                    ),
                    const SizedBox(height: 30),
                    _btnAccion(
                      "Registrar",
                      tipo == 'ingreso' ? verdeIngreso : naranjaGasto,
                      () {
                        final double? m = double.tryParse(mCtrl.text);
                        if (m != null && m > 0) {
                          _registrarMovimiento(
                            concepto: cCtrl.text,
                            monto: m,
                            categoria: catSel,
                            tipo: tipo,
                            fecha: DateTime.now(),
                          );
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 4. COMPONENTES DE UI ---
  Widget _buildInicio(Map<String, double> gastos, double totalG) => ListView(
    padding: const EdgeInsets.all(25),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _btnQuick(
            Icons.arrow_upward,
            "Ingreso",
            verdeIngreso,
            () => _abrirFormulario('ingreso'),
          ),
          _btnQuick(
            Icons.arrow_downward,
            "Gasto",
            naranjaGasto,
            () => _abrirFormulario('gasto'),
          ),
          _btnQuick(
            Icons.assessment,
            "Reporte",
            azulReportes,
            _modalGenerarReporte,
          ),
        ],
      ),
      const SizedBox(height: 35),
      const Text(
        "Gastos por Categoría",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 15),
      if (gastos.isEmpty)
        const Text("Sin movimientos")
      else
        ...gastos.entries
            .map((e) => _barraProgreso(e.key, e.value, totalG))
            .toList(),
    ],
  );

  Widget _headerPrincipal(double bal, double ing, double gas) => Container(
    padding: const EdgeInsets.fromLTRB(25, 40, 15, 30),
    decoration: BoxDecoration(
      color: azulFondo,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hola, ${userName ?? 'Usuario'}!",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  "Balance Actual",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted)
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/', (route) => false);
              },
            ),
          ],
        ),
        Text(
          "\$${bal.toStringAsFixed(2)}",
          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 25),
        Row(
          children: [
            _resumenBox("Ingresos", ing, Icons.add_circle, Colors.green),
            const SizedBox(width: 15),
            _resumenBox("Gastos", gas, Icons.remove_circle, Colors.redAccent),
          ],
        ),
      ],
    ),
  );

  Widget _resumenBox(String t, double m, IconData i, Color c) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(i, size: 14, color: c),
              const SizedBox(width: 5),
              Text(t),
            ],
          ),
          Text(
            "\$${m.toStringAsFixed(0)}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    ),
  );

  Widget _barraProgreso(String l, double v, double t) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(l), Text("\$${v.toStringAsFixed(0)}")],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: t > 0 ? v / t : 0,
          color: obtenerColor(l),
          backgroundColor: Colors.grey[200],
          minHeight: 8,
        ),
      ],
    ),
  );

  Widget _headerModalReporte(DateTime f) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: azulReportes,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
    ),
    child: Column(
      children: [
        const Text(
          "Reporte Detallado",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          "${f.month}/${f.year}",
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );

  Widget _headerModalInput(String t) => Padding(
    padding: const EdgeInsets.all(15),
    child: Text(
      "Nuevo ${t.toUpperCase()}",
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );

  Widget _campoInput(
    String l,
    String h,
    TextEditingController c, {
    bool esNum = false,
  }) => TextField(
    controller: c,
    keyboardType: esNum ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: l),
  );

  Widget _campoDropdown(
    String l,
    String v,
    List<String> ops,
    Function(String?) onC,
  ) => DropdownButtonFormField<String>(
    value: v,
    items: ops.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
    onChanged: onC,
  );

  Widget _btnAccion(String t, Color c, VoidCallback p) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: c),
      onPressed: p,
      child: Text(t, style: const TextStyle(color: Colors.white)),
    ),
  );

  Widget _btnQuick(IconData i, String t, Color c, VoidCallback p) =>
      GestureDetector(
        onTap: p,
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: c,
              child: Icon(i, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(t),
          ],
        ),
      );

  Widget _cardInformativa(String t, String v, IconData i, Color c) => Card(
    color: c.withOpacity(0.1),
    child: ListTile(
      leading: Icon(i, color: c),
      title: Text(t),
      subtitle: Text(
        v,
        style: TextStyle(color: c, fontWeight: FontWeight.bold),
      ),
    ),
  );

  Widget _navBar() => BottomNavigationBar(
    currentIndex: miIndice,
    onTap: (i) => setState(() => miIndice = i),
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
      BottomNavigationBarItem(icon: Icon(Icons.analytics), label: "Salud"),
      BottomNavigationBarItem(icon: Icon(Icons.history), label: "Historial"),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(uid)
            .collection('movimientos')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          double totalIng = 0, totalGas = 0;
          Map<String, double> cats = {};
          List<QueryDocumentSnapshot> docs = snapshot.data!.docs;

          for (var doc in docs) {
            final d = doc.data() as Map<String, dynamic>;
            double m = (d['monto'] as num).toDouble();
            if (d['tipo'] == 'ingreso') {
              totalIng += m;
            } else {
              totalGas += m;
              cats[d['categoria']] = (cats[d['categoria']] ?? 0) + m;
            }
          }

          return Column(
            children: [
              _headerPrincipal(totalIng - totalGas, totalIng, totalGas),
              Expanded(
                child: IndexedStack(
                  index: miIndice,
                  children: [
                    _buildInicio(cats, totalGas),
                    SaludScreen(
                      ingresos: totalIng,
                      gastos: totalGas,
                      categorias: cats,
                      obtenerColor: obtenerColor,
                    ),
                    HistorialScreen(docs: docs),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _navBar(),
    );
  }
}
