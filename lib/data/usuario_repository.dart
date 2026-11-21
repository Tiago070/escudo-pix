import 'package:sqflite/sqflite.dart';

import '../models/usuario.dart';

class UsuarioRepository {
  const UsuarioRepository(this.banco);

  final Database banco;

  Future<Usuario?> obter({int? id}) async {
    final registros = await banco.query(
      'usuario',
      where: id == null ? null : 'id = ?',
      whereArgs: id == null ? null : [id],
      orderBy: id == null ? 'id' : null,
      limit: 1,
    );
    return registros.isEmpty ? null : Usuario.fromMap(registros.first);
  }

  Future<int> criar(
    String nome, {
    int tamanhoFonte = 0,
    int tema = 0,
    int lembretes = 0,
    int? faixaEtaria,
    int? motivo,
  }) async {
    _validarTamanhoFonte(tamanhoFonte);
    _validarTema(tema);
    _validarLembretes(lembretes);
    _validarFaixaEtaria(faixaEtaria);
    _validarMotivo(motivo);
    return banco.insert('usuario', {
      'nome': nome,
      'tamanho_fonte': tamanhoFonte,
      'tema': tema,
      'lembretes': lembretes,
      'faixa_etaria': faixaEtaria,
      'motivo': motivo,
    });
  }

  Future<int> atualizarPerfil(
    int id,
    String nome,
    int? faixaEtaria,
    int? motivo,
  ) async {
    _validarFaixaEtaria(faixaEtaria);
    _validarMotivo(motivo);
    return banco.update(
      'usuario',
      {
        'nome': nome,
        'faixa_etaria': faixaEtaria,
        'motivo': motivo,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> atualizarTamanhoFonte(int id, int tamanhoFonte) async {
    _validarTamanhoFonte(tamanhoFonte);
    return banco.update(
      'usuario',
      {'tamanho_fonte': tamanhoFonte},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> atualizarTema(int id, int tema) async {
    _validarTema(tema);
    return banco.update(
      'usuario',
      {'tema': tema},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> atualizarLembretes(int id, int lembretes) async {
    _validarLembretes(lembretes);
    return banco.update(
      'usuario',
      {'lembretes': lembretes},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  void _validarTamanhoFonte(int tamanhoFonte) {
    if (tamanhoFonte < 0 || tamanhoFonte > 4) {
      throw ArgumentError.value(tamanhoFonte, 'tamanhoFonte');
    }
  }

  void _validarTema(int tema) {
    if (tema < 0 || tema > 2) {
      throw ArgumentError.value(tema, 'tema');
    }
  }

  void _validarLembretes(int lembretes) {
    if (lembretes < 0 || lembretes > 2) {
      throw ArgumentError.value(lembretes, 'lembretes');
    }
  }

  void _validarFaixaEtaria(int? faixaEtaria) {
    if (faixaEtaria != null && (faixaEtaria < 0 || faixaEtaria > 3)) {
      throw ArgumentError.value(faixaEtaria, 'faixaEtaria');
    }
  }

  void _validarMotivo(int? motivo) {
    if (motivo != null && (motivo < 0 || motivo > 4)) {
      throw ArgumentError.value(motivo, 'motivo');
    }
  }
}
