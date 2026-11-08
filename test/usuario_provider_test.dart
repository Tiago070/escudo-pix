import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/providers/usuario_provider.dart';

import 'helpers/banco_teste.dart';

void main() {
  test('carrega o primeiro usuário e marca o estado como carregado', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final provider = UsuarioProvider(UsuarioRepository(banco));
    addTearDown(provider.dispose);

    expect(provider.carregado, isFalse);
    await provider.carregar();

    expect(provider.carregado, isTrue);
    expect(provider.usuario?.id, usuarioId);
    expect(provider.usuario?.nome, 'Pessoa');
  });

  test('nome vazio cria usuário Visitante', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final provider = UsuarioProvider(UsuarioRepository(banco));
    addTearDown(provider.dispose);

    await provider.criar('   ');

    expect(provider.carregado, isTrue);
    expect(provider.usuario?.nome, 'Visitante');
    expect((await banco.query('usuario')).single['nome'], 'Visitante');
  });

  test('remove espaços externos do nome', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final provider = UsuarioProvider(UsuarioRepository(banco));
    addTearDown(provider.dispose);

    await provider.criar('  Ana  ');

    expect(provider.usuario?.nome, 'Ana');
  });
}
