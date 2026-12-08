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

//provider e uma ferramente que permite utilizar mesmos dados em telas diferentes.
//sem precisar passar variaveis manualmente

//metaprovider e a classe pra guardar as informacoes da meta (tipo a funcao de concluir)

//changenotifier e o que vai avisar pro flutter que alguma meta foi concluida
//verificando o MetaProvider

//