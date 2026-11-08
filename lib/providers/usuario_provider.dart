import 'package:flutter/foundation.dart';

import '../data/usuario_repository.dart';
import '../models/usuario.dart';

class UsuarioProvider extends ChangeNotifier {
  UsuarioProvider(this._repositorio);

  final UsuarioRepository _repositorio;
  Usuario? _usuario;
  bool _carregado = false;
  bool _descartado = false;

  Usuario? get usuario => _usuario;
  bool get carregado => _carregado;

  Future<void> carregar() async {
    final usuario = await _repositorio.obter();
    if (_descartado) {
      return;
    }
    _usuario = usuario;
    _carregado = true;
    notifyListeners();
  }

  Future<void> criar(String nome) async {
    final nomeFinal = nome.trim();
    final nomeUsuario = nomeFinal.isEmpty ? 'Visitante' : nomeFinal;
    final id = await _repositorio.criar(nomeUsuario);
    if (_descartado) {
      return;
    }
    _usuario = Usuario(id: id, nome: nomeUsuario);
    _carregado = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
