import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistorialScreen extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;

  const HistorialScreen({super.key, required this.docs});

  // Método para mostrar el formulario de edición y eliminación
  void _mostrarEditor(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final TextEditingController conceptoController = TextEditingController(
      text: data['concepto'],
    );
    final TextEditingController montoController = TextEditingController(
      text: data['monto'].toString(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Gestionar Movimiento",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: conceptoController,
              decoration: const InputDecoration(labelText: "Concepto"),
            ),
            TextField(
              controller: montoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Monto"),
            ),
            const SizedBox(height: 25),

            // FILA DE BOTONES DE ACCIÓN
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // --- BOTÓN ELIMINAR (Nuevo) ---
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () async {
                    // Confirmación opcional antes de borrar
                    bool? confirmar = await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("¿Eliminar registro?"),
                        content: const Text(
                          "Esta acción no se puede deshacer.",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("CANCELAR"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              "ELIMINAR",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmar == true) {
                      // Acción de eliminar en Firebase
                      await doc.reference.delete();
                      Navigator.pop(context); // Cierra el editor

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Movimiento eliminado exitosamente"),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete_forever),
                  label: const Text("Eliminar"),
                ),

                // --- BOTÓN GUARDAR (Actualizado) ---
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () async {
                    // Actualización en Firebase
                    await doc.reference.update({
                      'concepto': conceptoController.text,
                      'monto': double.tryParse(montoController.text) ?? 0,
                    });
                    Navigator.pop(context); // Cierra el editor
                  },
                  icon: const Icon(Icons.save),
                  label: const Text("Guardar"),
                ),
              ],
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Si la lista está vacía, mostramos un mensaje
    if (docs.isEmpty) {
      return const Center(child: Text("No hay movimientos registrados."));
    }

    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, i) {
        final d = docs[i].data() as Map<String, dynamic>;
        bool es = d['tipo'] == 'ingreso';

        String fechaTexto = "";
        if (d['fecha'] != null) {
          DateTime f = (d['fecha'] as Timestamp).toDate();
          fechaTexto = " - ${f.day}/${f.month}/${f.year}";
        }

        return ListTile(
          onTap: () =>
              _mostrarEditor(context, docs[i]), // Acción de editar/eliminar
          leading: CircleAvatar(
            backgroundColor: es
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            child: Icon(
              es ? Icons.arrow_upward : Icons.arrow_downward,
              color: es ? Colors.green : Colors.red,
            ),
          ),
          title: Text(
            d['concepto'] ?? 'Sin nombre',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text("${d['categoria']}$fechaTexto"),
          trailing: Text(
            "\$${d['monto']}",
            style: TextStyle(
              color: es ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        );
      },
    );
  }
}
