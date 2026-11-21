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

  Future<void> criar(
    String nome, {
    int? faixaEtaria,
    int? motivo,
  }) async {
    final nomeFinal = nome.trim();
    final nomeUsuario = nomeFinal.isEmpty ? 'Visitante' : nomeFinal;
    final tamanhoFonte = (faixaEtaria == 2 || faixaEtaria == 3) ? 1 : 0;
    final id = await _repositorio.criar(
      nomeUsuario,
      tamanhoFonte: tamanhoFonte,
      faixaEtaria: faixaEtaria,
      motivo: motivo,
    );
    if (_descartado) {
      return;
    }
    _usuario = Usuario(
      id: id,
      nome: nomeUsuario,
      tamanhoFonte: tamanhoFonte,
      faixaEtaria: faixaEtaria,
      motivo: motivo,
    );
    _carregado = true;
    notifyListeners();
  }

  Future<void> atualizarPerfil(
    String nome,
    int? faixaEtaria,
    int? motivo,
  ) async {
    final usuarioAtual = _usuario;
    if (usuarioAtual?.id == null) {
      throw StateError('Usuário não carregado.');
    }
    final nomeFinal = nome.trim();
    final nomeUsuario = nomeFinal.isEmpty ? 'Visitante' : nomeFinal;
    await _repositorio.atualizarPerfil(
      usuarioAtual!.id!,
      nomeUsuario,
      faixaEtaria,
      motivo,
    );
    if (_descartado) {
      return;
    }
    _usuario = Usuario(
      id: usuarioAtual.id,
      nome: nomeUsuario,
      tamanhoFonte: usuarioAtual.tamanhoFonte,
      tema: usuarioAtual.tema,
      lembretes: usuarioAtual.lembretes,
      faixaEtaria: faixaEtaria,
      motivo: motivo,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
