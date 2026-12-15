import 'package:assistentemovel/paginas/splash_page.dart';
import 'package:assistentemovel/providers/destino_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => DestinoProvider(),
      child: MaterialApp(home: SplashPage()),
    ),
  );
}