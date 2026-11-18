import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/data/historico_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cria todas as tabelas do esquema', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    final tabelas = await banco.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final nomes = tabelas.map((tabela) => tabela['name']).toSet();

    expect(
      nomes,
      containsAll([
        'usuario',
        'tipo_golpe',
        'cenario',
        'mensagem',
        'opcao',
        'sinal_alerta',
        'cenario_sinal',
        'tentativa',
        'escolha',
      ]),
    );
  });

  test('a carga inicial é idempotente e preserva dados existentes', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.update(
      'cenario',
      {'titulo': 'Título já existente'},
      where: 'id = ?',
      whereArgs: [cenarioId],
    );
    await carregarCenariosDeTeste(banco);

    expect(await banco.query('tipo_golpe'), hasLength(1));
    expect(await banco.query('sinal_alerta'), hasLength(3));
    expect(await banco.query('cenario'), hasLength(1));
    expect(await banco.query('mensagem'), hasLength(2));
    expect(await banco.query('opcao'), hasLength(6));
    expect(
      (await banco.query('cenario')).single['titulo'],
      'Título já existente',
    );
  });

  test(
    'acrescenta cenário e preserva tentativa concluída na recarga',
    () async {
      final banco = await abrirBancoDeTeste();
      addTearDown(banco.close);
      await carregarCenariosDeTeste(banco);

      final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
      final cenarioId = (await banco.query('cenario')).single['id'] as int;
      final repositorio = TentativaRepository(banco);
      final tentativaId = await repositorio.iniciar(
        usuarioId: usuarioId,
        cenarioId: cenarioId,
      );
      final mensagens = await banco.query(
        'mensagem',
        where: 'cenario_id = ?',
        whereArgs: [cenarioId],
        orderBy: 'ordem',
      );
      for (final mensagem in mensagens) {
        final opcoes = await banco.query(
          'opcao',
          where: 'mensagem_id = ? AND pontos = 2',
          whereArgs: [mensagem['id']],
          limit: 1,
        );
        await repositorio.registrarEscolha(
          tentativaId: tentativaId,
          opcaoId: opcoes.single['id'] as int,
        );
      }
      await repositorio.concluir(tentativaId: tentativaId);
      final tentativaAntes = (await banco.query(
        'tentativa',
        where: 'id = ?',
        whereArgs: [tentativaId],
      )).single;

      final dados = jsonDecode(
        await File('test/fixtures/cenarios_teste.json').readAsString(),
      ) as Map<String, dynamic>;
      final cenarioNovo = Map<String, dynamic>.from(
        dados['cenarios'].single as Map,
      );
      cenarioNovo['codigo'] = 'parente_urgente_02';
      cenarioNovo['titulo'] = 'Outro cenário de teste';
      dados['cenarios'] = [...dados['cenarios'] as List<dynamic>, cenarioNovo];
      await carregarCenariosDeTeste(
        banco,
        pacote: CenariosTesteBundle(conteudo: jsonEncode(dados)),
      );

      expect(await banco.query('tipo_golpe'), hasLength(1));
      expect(await banco.query('sinal_alerta'), hasLength(3));
      expect(await banco.query('cenario'), hasLength(2));
      expect(await banco.query('mensagem'), hasLength(4));
      expect(await banco.query('opcao'), hasLength(12));
      expect(await banco.query('cenario_sinal'), hasLength(6));
      expect(await banco.query('tentativa'), hasLength(1));
      expect(await banco.query('escolha'), hasLength(2));
      expect(
        (await banco.query(
          'cenario',
          where: 'codigo = ?',
          whereArgs: ['parente_urgente_02'],
        )),
        hasLength(1),
      );
      expect(
        (await banco.query(
          'tentativa',
          where: 'id = ?',
          whereArgs: [tentativaId],
        )).single,
        tentativaAntes,
      );
    },
  );

  test('rejeita violações de chave estrangeira e de CHECK', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    await expectLater(
      banco.insert('cenario', {
        'codigo': 'sem_tipo',
        'tipo_golpe_id': 999,
        'titulo': 'Inválido',
        'eh_legitimo': 0,
        'explicacao_final': 'Inválido',
      }),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      banco.insert('usuario', {'nome': 'Pessoa', 'tamanho_fonte': 3}),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      banco.insert('opcao', {
        'mensagem_id': 999,
        'texto': 'Inválida',
        'pontos': 3,
        'consequencia': 'Inválida',
        'explicacao': 'Inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('rejeita opção com 3 pontos e mensagem_id válido', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    final mensagemId = (await banco.query('mensagem')).first['id'] as int;

    await expectLater(
      banco.insert('opcao', {
        'mensagem_id': mensagemId,
        'texto': 'Opção inválida',
        'pontos': 3,
        'consequencia': 'Inválida',
        'explicacao': 'Inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('rejeita mensagem com cenario_id inexistente', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    await expectLater(
      banco.insert('mensagem', {
        'cenario_id': 999,
        'ordem': 1,
        'remetente': 'Pessoa',
        'texto': 'Mensagem inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('desempenho ignora tentativas incompletas', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);

    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': '2026-01-01T10:00:00.000',
      'concluida': 1,
      'pontos_obtidos': 5,
      'pontos_maximos': 10,
      'resultado': 1,
    });
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': '2026-01-02T10:00:00.000',
      'pontos_obtidos': 99,
      'pontos_maximos': 100,
    });
    await banco.insert('tipo_golpe', {
      'codigo': 'sem_tentativas',
      'nome': 'Sem tentativas',
      'tema': 'Tema sem tentativas',
      'descricao': 'Tipo sem tentativas concluídas.',
      'orientacoes': 'Continue com cuidado.',
    });

    final historico = HistoricoRepository(banco);
    final desempenho = await historico.desempenhoPorTipo();
    final tentativas = await historico.listarConcluidas();

    expect(desempenho, hasLength(2));
    final desempenhoComTentativas = desempenho.firstWhere(
      (tipo) => tipo.nome == 'Falso parente',
    );
    final desempenhoSemTentativas = desempenho.firstWhere(
      (tipo) => tipo.nome == 'Sem tentativas',
    );
    expect(desempenhoComTentativas.pontosObtidos, 5);
    expect(desempenhoComTentativas.pontosMaximos, 10);
    expect(desempenhoComTentativas.proporcao, 0.5);
    expect(desempenhoSemTentativas.pontosObtidos, 0);
    expect(desempenhoSemTentativas.pontosMaximos, 0);
    expect(desempenhoSemTentativas.proporcao, 0);
    expect(tentativas, hasLength(1));
    expect(tentativas.single.resultado, 1);
  });

  test('desempenho inclui tipo sem nenhuma tentativa', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    await banco.insert('tipo_golpe', {
      'codigo': 'sem_cenario',
      'nome': 'Outro tipo',
      'tema': 'Outro tema',
      'descricao': 'Tipo sem cenário.',
      'orientacoes': 'Confirme as informações.',
    });

    final desempenho = await HistoricoRepository(
      banco,
    ).desempenhoPorTipo();
    final tipo = desempenho.singleWhere(
      (entrada) => entrada.nome == 'Outro tipo',
    );

    expect(tipo.pontosObtidos, 0);
    expect(tipo.pontosMaximos, 0);
    expect(tipo.proporcao, 0);
  });
}
