import 'package:flutter/foundation.dart';

import '../data/usuario_repository.dart';
import '../models/usuario.dart';

enum EscalaFonte {
  normal(1.0, 'Normal'),
  grande(1.25, 'Grande'),
  muitoGrande(1.5, 'Muito grande'),
  extraGrande(1.75, 'Extra grande'),
  maximo(2.0, 'Máximo');

  const EscalaFonte(this.multiplicador, this.rotulo);

  final double multiplicador;
  final String rotulo;
}

class FonteProvider extends ChangeNotifier {
  FonteProvider(this._repositorio);

  final UsuarioRepository _repositorio;
  EscalaFonte _escala = EscalaFonte.normal;
  int? _ultimoUsuarioId;
  bool _sincronizado = false;

  EscalaFonte get escala => _escala;
  double get multiplicador => _escala.multiplicador;

  void sincronizar(Usuario? usuario) {
    final usuarioId = usuario?.id;
    if (_sincronizado && usuarioId == _ultimoUsuarioId) {
      return;
    }

    _sincronizado = true;
    _ultimoUsuarioId = usuarioId;

    final indice = (usuario?.tamanhoFonte ?? EscalaFonte.normal.index)
        .clamp(0, EscalaFonte.values.length - 1);
    final novaEscala = EscalaFonte.values[indice];
    if (_escala == novaEscala) {
      return;
    }

    _escala = novaEscala;
    notifyListeners();
  }

  Future<bool> definirEscala(EscalaFonte escala) async {
    final escalaAnterior = _escala;
    _escala = escala;
    notifyListeners();

    final usuarioId = _ultimoUsuarioId;
    if (!_sincronizado || usuarioId == null) {
      return true;
    }

    try {
      await _repositorio.atualizarTamanhoFonte(usuarioId, escala.index);
      return true;
    } catch (_) {
      _escala = escalaAnterior;
      notifyListeners();
      return false;
    }
  }
}
