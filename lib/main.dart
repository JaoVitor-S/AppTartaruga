import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lembretes.dart';
import 'lembrete_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LembreteProvider()..carregar()),
      ],
      child: const MaterialApp(home: Lembretes()),
    ),
  );
}