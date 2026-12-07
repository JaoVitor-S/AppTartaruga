import 'package:assistentemovel/domain/meta.dart';
import 'package:assistentemovel/provider/meta_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MetasConcluidas extends StatefulWidget {
  const MetasConcluidas({super.key});

  @override
  State<MetasConcluidas> createState() => _MetasConcluidasState();
}

class _MetasConcluidasState extends State<MetasConcluidas> {
  @override
  Widget build(BuildContext context) {
    // Lendo as metas concluidas guardadas no Provider
    List<Meta> listaMetas = context.watch<MetaProvider>().concluidas;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[900],
        title: Text('Metas Concluídas'),
        centerTitle: true,
        titleTextStyle: TextStyle(fontSize: 24),
      ),
      body: ListView.builder(
        itemCount: listaMetas.length,
        itemBuilder: (context, i) {
          Meta meta = listaMetas[i];
          return ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text(meta.titulo),
          );
        },
      ),
    );
  }
}