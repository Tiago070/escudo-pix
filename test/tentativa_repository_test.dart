import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/core/resultado_cenario.dart';
import 'package:escudo_pix/data/carga_inicial.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';

import 'helpers/banco_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({int usuarioId, int cenarioId})> carregarDados(Database banco) async {
    await CargaInicial(banco).carregar();
    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    return (usuarioId: usuarioId, cenarioId: cenarioId);
  }

  Future<List<int>> opcoesPorPontos(Database banco, int ordem) async {
    final mensagens = await banco.query(
      'mensagem',
      where: 'ordem = ?',
      whereArgs: [ordem],
    );
    return (await banco.query(
      'opcao',
      where: 'mensagem_id = ?',
      whereArgs: [mensagens.single['id']],
      orderBy: 'pontos DESC',
    )).map<int>((opcao) => opcao['id'] as int).toList();
  }

  test('conclui tentativa com opções adequadas', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );

    for (final ordem in [1, 2]) {
      final opcoes = await opcoesPorPontos(banco, ordem);
      await repositorio.registrarEscolha(
        tentativaId: tentativaId,
        opcaoId: opcoes.first,
      );
    }

    expect(
      await repositorio.concluir(tentativaId: tentativaId),
      ResultadoCenario.adequado,
    );
    final tentativa = (await banco.query(
      'tentativa',
      where: 'id = ?',
      whereArgs: [tentativaId],
    )).single;
    expect(tentativa['pontos_obtidos'], 4);
    expect(tentativa['pontos_maximos'], 4);
    expect(tentativa['concluida'], 1);
    expect(tentativa['resultado'], ResultadoCenario.adequado.valor);
  });

  test('escolha crítica resulta em tentativa inadequada', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    final primeiraEtapa = await opcoesPorPontos(banco, 1);
    final segundaEtapa = await opcoesPorPontos(banco, 2);

    await repositorio.registrarEscolha(
      tentativaId: tentativaId,
      opcaoId: primeiraEtapa.first,
    );
    await repositorio.registrarEscolha(
      tentativaId: tentativaId,
      opcaoId: segundaEtapa.last,
    );

    expect(
      await repositorio.concluir(tentativaId: tentativaId),
      ResultadoCenario.inadequado,
    );
  });

  test('rejeita uma segunda escolha na mesma etapa', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    final opcoes = await opcoesPorPontos(banco, 1);
    await repositorio.registrarEscolha(
      tentativaId: tentativaId,
      opcaoId: opcoes.first,
    );

    await expectLater(
      repositorio.registrarEscolha(
        tentativaId: tentativaId,
        opcaoId: opcoes.last,
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('rejeita opção que pertence a outro cenário', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final tipoId = (await banco.query('tipo_golpe')).single['id'] as int;
    final outroCenarioId = await banco.insert('cenario', {
      'codigo': 'outro_cenario_teste',
      'tipo_golpe_id': tipoId,
      'titulo': 'Outro cenário',
      'eh_legitimo': 0,
      'explicacao_final': 'Cenário inserido para teste.',
    });
    final mensagemId = await banco.insert('mensagem', {
      'cenario_id': outroCenarioId,
      'ordem': 1,
      'remetente': 'Pessoa',
      'texto': 'Mensagem de teste.',
    });
    final opcaoOutroCenario = await banco.insert('opcao', {
      'mensagem_id': mensagemId,
      'texto': 'Opção de teste.',
      'pontos': 2,
      'consequencia': 'Consequência de teste.',
      'explicacao': 'Explicação de teste.',
    });
    final tentativaId = await TentativaRepository(banco)
        .iniciar(usuarioId: dados.usuarioId, cenarioId: dados.cenarioId);

    await expectLater(
      TentativaRepository(
        banco,
      ).registrarEscolha(tentativaId: tentativaId, opcaoId: opcaoOutroCenario),
      throwsArgumentError,
    );
  });

  test('não conclui tentativa com etapa sem resposta', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    final opcao = (await opcoesPorPontos(banco, 1)).first;
    await repositorio.registrarEscolha(
      tentativaId: tentativaId,
      opcaoId: opcao,
    );

    await expectLater(
      repositorio.concluir(tentativaId: tentativaId),
      throwsA(isA<StateError>()),
    );
  });

  test('não permite concluir duas vezes', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    for (final ordem in [1, 2]) {
      final opcao = (await opcoesPorPontos(banco, ordem)).first;
      await repositorio.registrarEscolha(
        tentativaId: tentativaId,
        opcaoId: opcao,
      );
    }
    await repositorio.concluir(tentativaId: tentativaId);

    await expectLater(
      repositorio.concluir(tentativaId: tentativaId),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'abandonar tentativa concluída não altera resultado nem pontuação',
    () async {
      final banco = await abrirBancoDeTeste();
      addTearDown(banco.close);
      final dados = await carregarDados(banco);
      final repositorio = TentativaRepository(banco);
      final tentativaId = await repositorio.iniciar(
        usuarioId: dados.usuarioId,
        cenarioId: dados.cenarioId,
      );
      for (final ordem in [1, 2]) {
        final opcao = (await opcoesPorPontos(banco, ordem)).first;
        await repositorio.registrarEscolha(
          tentativaId: tentativaId,
          opcaoId: opcao,
        );
      }
      await repositorio.concluir(tentativaId: tentativaId);
      final anterior = (await banco.query(
        'tentativa',
        where: 'id = ?',
        whereArgs: [tentativaId],
      )).single;

      await expectLater(
        repositorio.abandonar(tentativaId),
        throwsA(isA<StateError>()),
      );
      final atual = (await banco.query(
        'tentativa',
        where: 'id = ?',
        whereArgs: [tentativaId],
      )).single;
      expect(atual['concluida'], anterior['concluida']);
      expect(atual['pontos_obtidos'], anterior['pontos_obtidos']);
      expect(atual['pontos_maximos'], anterior['pontos_maximos']);
      expect(atual['resultado'], anterior['resultado']);
    },
  );

  test('abandonar tentativa em andamento mantém resultado nulo', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final repositorio = TentativaRepository(banco);
    final tentativaId = await repositorio.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    await repositorio.abandonar(tentativaId);

    final tentativa = (await banco.query(
      'tentativa',
      where: 'id = ?',
      whereArgs: [tentativaId],
    )).single;
    expect(tentativa['concluida'], 0);
    expect(tentativa['resultado'], isNull);
  });
}
