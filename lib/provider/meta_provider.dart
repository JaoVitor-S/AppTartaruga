import 'package:assistentemovel/domain/meta.dart';
import 'package:flutter/material.dart';

class MetaProvider extends ChangeNotifier {
  List<Meta> _concluidas = [];

  List<Meta> get concluidas => _concluidas;

  addConcluida(Meta meta) {

    if (!isConcluida(meta)) {
      _concluidas.add(meta);
    } else {
      removeConcluida(meta);
    }

    notifyListeners();
  }
  //caso a meta nao esteja na lista, da pra adicionar
  //e se ja estiver, ele remove da lista



  removeConcluida(Meta meta) {
    for (int i = 0; i < _concluidas.length; i++) {
      if (_concluidas[i].id == meta.id) {
        _concluidas.removeAt(i);
        break;
      }
    }
  }
  //procura a meta pelo id e apaga



  bool isConcluida(Meta meta) {

    for (var m in _concluidas) {
      if (m.id == meta.id) {
        return true;
      }
    }

    return false;
  } //procura a meta na lista
//usado pra saber se o icone deve estar marcado como concluido ou nao
}