import 'package:flutter_test/flutter_test.dart';
import 'package:escudo_pix/data/carga_inicial.dart';
import 'package:escudo_pix/data/cenario_repository.dart';

import 'helpers/banco_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lista cenários por tema com seus IDs', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();

    final cenarios = await CenarioRepository(
      banco,
    ).listarPorTema(usuarioId: null);
    final resumos = cenarios['Mensagens de pessoas conhecidas']!;

    expect(resumos, hasLength(1));
    expect(resumos.single.id, greaterThan(0));
    expect(resumos.single.titulo, 'Uma mensagem inesperada');
  });

  test('carrega cenário completo com mensagens, opções e sinais', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();
    final cenarioId = (await banco.query('cenario')).single['id'] as int;

    final cenario = await CenarioRepository(banco).carregarCompleto(cenarioId);

    expect(cenario, isNotNull);
    expect(cenario!.mensagens, hasLength(2));
    expect(cenario.mensagens.map((mensagem) => mensagem.opcoes.length), [3, 3]);
    expect(cenario.sinais, hasLength(3));
  });

  test('retorna null para cenário inexistente', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    expect(await CenarioRepository(banco).carregarCompleto(999), isNull);
  });

  test('marca apenas cenários concluídos pelo usuário informado', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();
    final usuarioId = await banco.insert('usuario', {'nome': 'Visitante'});
    final outroUsuarioId = await banco.insert('usuario', {'nome': 'Outra pessoa'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    final data = DateTime.utc(2026).toIso8601String();

    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': data,
      'concluida': 1,
    });
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': data,
      'concluida': 1,
    });
    await banco.insert('tentativa', {
      'usuario_id': outroUsuarioId,
      'cenario_id': cenarioId,
      'data': data,
      'concluida': 0,
    });

    final repository = CenarioRepository(banco);
    final cenariosUsuario = await repository.listarPorTema(
      usuarioId: usuarioId,
    );
    final cenariosOutroUsuario = await repository.listarPorTema(
      usuarioId: outroUsuarioId,
    );

    expect(cenariosUsuario.values.single.single.concluido, isTrue);
    expect(cenariosOutroUsuario.values.single.single.concluido, isFalse);
  });
}
