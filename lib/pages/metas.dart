import 'package:assistentemovel/provider/meta_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dicas.dart';
import '../api/metas_api.dart';
import '../domain/meta.dart';
import 'map_page.dart';
import 'metas_concluidas.dart';

class Metas extends StatefulWidget {
  @override
  State<Metas> createState() => _MetasState(); //cria a máquina que faz o recarregamento possível
}

class _MetasState extends State<Metas> {
  // List<Meta> listaMetas = [];
  late Future<List<Meta>> futureLista;

  @override
  void initState() { //metodo que é executado quando a tela carrega

    super.initState();

    futureLista = MetasApi().listarMetas(); //busca os dados na API fake
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[900],
        title: Text('Assistente Acadêmico.'),
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 24,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.check_circle_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => MetasConcluidas()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.map_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => MapPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.lightbulb_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => Dicas()),
                //funciona como se fosse uma carta por cima de outra carta, podendo tirar a carta de cima pra voltar à de baixo
              );
            },
          ),
        ],
      ),

      body: FutureBuilder(
        future: futureLista,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List<Meta> listaMetas = snapshot.requireData;
            return buildListView(listaMetas);
          }

          return Center(child: CircularProgressIndicator());
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: Icon(
          Icons.add,
          size: 15,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            label: 'Lembretes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            label: 'Atividades',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes),
            label: 'Metas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  buildListView(List<Meta> listaMetas) {
    // Observando o Provider para atualizar as estrelas
    MetaProvider provider = context.watch<MetaProvider>();

    return ListView.builder(
      //constroi a lista com base nos dados buscados
      itemCount: listaMetas.length,
      //define o tamanho da lista

      itemBuilder: (context, i) {
        //laço de repetição em que, nesse caso, ele vai repetir oq estiver dentro dele até que seja do tamanho da lista
        Meta meta = listaMetas[i];
        //pega a meta correspondente a linha atual
        return ListTile(
          leading: Icon(Icons.keyboard_double_arrow_right_sharp),
          title: Text(meta.titulo),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  context.read<MetaProvider>().addConcluida(meta);
                },
                icon: Icon(
                  Icons.check,
                  color: provider.isConcluida(meta) ? Colors.green : Colors.grey,
                ),
              ),
              SizedBox(width: 12),
              Icon(Icons.edit),
              SizedBox(width: 12),
              Icon(Icons.delete),
            ],
          ),
        );
      },
    );
  }
}