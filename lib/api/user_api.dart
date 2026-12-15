import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:assistentemovel/dominios/user.dart';

class UserApi {
  final dio = Dio();

  // Cole aqui o "Server" copiado do dbfake + a rota (ex.: .../users)
  static const String _url =
      'https://fake-db-pi.vercel.app/dbfake/@WBE8QB10vzn4/JaoVitor-S/API_fake/users';

  // baixa a lista de usuarios e mostra no console o que a API respondeu
  Future<List<User>> _baixarUsuarios() async {
    final response = await dio.get(_url);
    print('API status: ${response.statusCode}');
    print('API resposta: ${response.data}');

    dynamic dados = response.data;
    if (dados is String) dados = jsonDecode(dados);
    if (dados is! List) {
      throw Exception('A rota não devolveu uma lista. Confira o nome da rota.');
    }

    return dados
        .map<User>((j) => User.fromJson(Map<String, dynamic>.from(j)))
        .toList();
  }

  Future<bool> login(String username, String password) async {
    try {
      final usuarios = await _baixarUsuarios();
      return usuarios.any(
            (u) => u.username == username && u.password == password,
      );
    } catch (e) {
      print('erro na API: $e');
      return false;
    }
  }

  Future<List<User>> buscarUsuarios() async {
    try {
      return await _baixarUsuarios();
    } catch (e) {
      throw Exception('erro ao carregar usuarios da API Fake: $e');
    }
  }
}