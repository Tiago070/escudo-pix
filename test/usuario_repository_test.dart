import 'package:flutter_test/flutter_test.dart';
import 'package:escudo_pix/data/usuario_repository.dart';

import 'helpers/banco_teste.dart';

void main() {
  test('cria e obtém um usuário', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final repositorio = UsuarioRepository(banco);

    final id = await repositorio.criar('Pessoa', tamanhoFonte: 1);
    final usuario = await repositorio.obter(id: id);

    expect(usuario?.id, id);
    expect(usuario?.nome, 'Pessoa');
    expect(usuario?.tamanhoFonte, 1);
  });

  test('obter sem usuários retorna null', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    expect(await UsuarioRepository(banco).obter(), isNull);
  });

  test('rejeita tamanho de fonte fora do intervalo', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    expect(
      () => UsuarioRepository(banco).atualizarTamanhoFonte(1, 5),
      throwsArgumentError,
    );
  });
}
