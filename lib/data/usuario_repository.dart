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

  Future<int> criar(String nome, {int tamanhoFonte = 0}) async {
    _validarTamanhoFonte(tamanhoFonte);
    return banco.insert('usuario', {
      'nome': nome,
      'tamanho_fonte': tamanhoFonte,
    });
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

  void _validarTamanhoFonte(int tamanhoFonte) {
    if (tamanhoFonte < 0 || tamanhoFonte > 2) {
      throw ArgumentError.value(tamanhoFonte, 'tamanhoFonte');
    }
  }
}
