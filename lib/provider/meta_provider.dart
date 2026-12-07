import 'package:assistentemovel/domain/meta.dart';
import 'package:flutter/material.dart';

class MetaProvider extends ChangeNotifier {
  List<Meta> _concluidas = [];

  List<Meta> get concluidas => _concluidas;

  addConcluida(Meta meta) {
    // Se a meta nao estiver na lista
    // Posso adicionar a meta
    if (!isConcluida(meta)) {
      _concluidas.add(meta);
    } else {
      removeConcluida(meta);
    }

    notifyListeners();
  }

  removeConcluida(Meta meta) {
    for (int i = 0; i < _concluidas.length; i++) {
      if (_concluidas[i].id == meta.id) {
        _concluidas.removeAt(i);
        break;
      }
    }
  }

  bool isConcluida(Meta meta) {
    // Procurando a meta na lista
    for (var m in _concluidas) {
      if (m.id == meta.id) {
        return true;
      }
    }

    return false;
  }
}