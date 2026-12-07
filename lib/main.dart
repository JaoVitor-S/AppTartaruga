import 'package:assistentemovel/provider/meta_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/metas.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => MetaProvider())],
      child: MaterialApp(home: Metas()),
    ),
  );
}