//tela raissa linda

import 'package:flutter/material.dart';

class UsuarioProvider extends ChangeNotifier {
  String nome = '';
  String email = '';

  void cadastrarUsuario(String novoNome, String novoEmail) {
    nome = novoNome;
    email = novoEmail;

    notifyListeners();
  }
}