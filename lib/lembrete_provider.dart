import 'package:flutter/material.dart';
import '../lembrete.dart';
import '../lembretes_api.dart';

class LembreteProvider extends ChangeNotifier {
  final List<Lembrete> lembretes = [];

  // Carrega os dados da fake API sem apagar o que foi adicionado no app
  Future<void> carregar() async {
    final daApi = await LembretesApi().listarLembretes();
    lembretes.insertAll(0, daApi);
    notifyListeners();
  }

  void adicionar(Lembrete lembrete) {
    lembretes.add(lembrete);
    notifyListeners();
  }

  void atualizar(Lembrete antigo, Lembrete novo) {
    final i = lembretes.indexOf(antigo);
    if (i == -1) return;
    lembretes[i] = novo;
    notifyListeners();
  }

  void remover(Lembrete lembrete) {
    lembretes.remove(lembrete);
    notifyListeners();
  }
}