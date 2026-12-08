import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lembrete_provider.dart';
import 'lembrete.dart';

class AdcLembretes extends StatelessWidget {
  final tituloController = TextEditingController();
  final horarioController = TextEditingController();
  final dataController = TextEditingController();

  AdcLembretes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Adicionar Lembrete")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: tituloController,
              decoration: const InputDecoration(labelText: "Título"),
            ),
            TextField(
              controller: horarioController,
              decoration: const InputDecoration(labelText: "Horário"),
            ),
            TextField(
              controller: dataController,
              decoration: const InputDecoration(labelText: "Data"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (tituloController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Informe o título.")),
                  );
                  return;
                }
                // Registro no Provider
                context.read<LembreteProvider>().adicionar(
                  Lembrete(
                    titulo: tituloController.text.trim(),
                    horario: horarioController.text.trim(),
                    data: dataController.text.trim(),
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text("Salvar"),
            ),
          ],
        ),
      ),
    );
  }
}