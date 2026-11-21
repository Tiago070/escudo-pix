import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/usuario_repository.dart';
import '../models/usuario.dart';

class AparenciaProvider extends ChangeNotifier {
  AparenciaProvider(this._repositorio);

  final UsuarioRepository _repositorio;
  TemaAparencia _tema = TemaAparencia.claro;
  int? _ultimoUsuarioId;
  bool _sincronizado = false;

  TemaAparencia get tema => _tema;
  ThemeData get themeData => AppTheme.tema(_tema);

  void sincronizar(Usuario? usuario) {
    final usuarioId = usuario?.id;
    if (_sincronizado && usuarioId == _ultimoUsuarioId) {
      return;
    }

    _sincronizado = true;
    _ultimoUsuarioId = usuarioId;

    final indice = (usuario?.tema ?? TemaAparencia.claro.index)
        .clamp(0, TemaAparencia.values.length - 1);
    final novoTema = TemaAparencia.values[indice];
    if (_tema == novoTema) {
      return;
    }

    _tema = novoTema;
    notifyListeners();
  }

  Future<bool> definirTema(TemaAparencia tema) async {
    final temaAnterior = _tema;
    _tema = tema;
    notifyListeners();

    final usuarioId = _ultimoUsuarioId;
    if (!_sincronizado || usuarioId == null) {
      return true;
    }

    try {
      await _repositorio.atualizarTema(usuarioId, tema.index);
      return true;
    } catch (_) {
      _tema = temaAnterior;
      notifyListeners();
      return false;
    }
  }
}
