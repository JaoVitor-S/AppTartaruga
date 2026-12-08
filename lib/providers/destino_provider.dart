import 'package:flutter/foundation.dart';

class DestinoProvider extends ChangeNotifier {
  String? _nome;
  double? _distanciaKm;

  String? get nome => _nome;
  double? get distanciaKm => _distanciaKm;
  bool get temDestino => _nome != null;

  // chamado na tela do mapa (REGISTRA o valor)
  void registrar(String nome, double distanciaKm) {
    _nome = nome;
    _distanciaKm = distanciaKm;
    notifyListeners();
  }

  void limpar() {
    _nome = null;
    _distanciaKm = null;
    notifyListeners();
  }
}