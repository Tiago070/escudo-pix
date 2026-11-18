import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/core/resultado_cenario.dart';
import 'package:escudo_pix/data/cenario_repository.dart';
import 'package:escudo_pix/data/historico_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';
import 'package:escudo_pix/providers/treino_provider.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({int usuarioId, int cenarioId})> carregarDados(Database banco) async {
    await carregarCenariosDeTeste(banco);
    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    return (usuarioId: usuarioId, cenarioId: cenarioId);
  }

  TreinoProvider criarProvider(Database banco, {Random? random}) {
    return TreinoProvider(
      CenarioRepository(banco),
      TentativaRepository(banco),
      random: random,
    );
  }

  Future<void> escolherOpcaoAdequada(TreinoProvider provider) async {
    final opcao = provider.opcoesExibidas.firstWhere(
      (opcao) => opcao.pontos == 2,
    );
    await provider.escolher(opcao);
  }

  test('conclui o treino com resultado adequado', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final provider = criarProvider(banco);
    addTearDown(provider.dispose);

    await provider.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    expect(provider.fase, FaseTreino.conversa);
    expect(provider.numeroEtapa, 1);
    expect(provider.totalEtapas, 2);

    for (var etapa = 0; etapa < provider.totalEtapas; etapa++) {
      await escolherOpcaoAdequada(provider);
      expect(provider.fase, FaseTreino.feedback);
      await provider.avancar();
    }

    expect(provider.fase, FaseTreino.resumo);
    expect(provider.resultado, ResultadoCenario.adequado);
    expect(provider.pontosObtidos, 4);
    expect(provider.pontosMaximos, 4);
    expect(provider.escolhidas, hasLength(2));

    final tentativa = (await banco.query('tentativa')).single;
    expect(tentativa['concluida'], 1);
    expect(tentativa['resultado'], ResultadoCenario.adequado.valor);
  });

  test('escolha crítica produz resultado inadequado', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final provider = criarProvider(banco);
    addTearDown(provider.dispose);

    await provider.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    await escolherOpcaoAdequada(provider);
    await provider.avancar();
    final opcaoCritica = provider.opcoesExibidas.firstWhere(
      (opcao) => opcao.critica,
    );
    await provider.escolher(opcaoCritica);
    await provider.avancar();

    expect(provider.fase, FaseTreino.resumo);
    expect(provider.resultado, ResultadoCenario.inadequado);
  });

  test('sair no meio mantém tentativa incompleta fora do desempenho', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final provider = criarProvider(banco);
    addTearDown(provider.dispose);

    await provider.iniciar(
      usuarioId: dados.usuarioId,
      cenarioId: dados.cenarioId,
    );
    await escolherOpcaoAdequada(provider);
    await provider.sair();

    expect(provider.fase, FaseTreino.inativo);
    final tentativa = (await banco.query('tentativa')).single;
    expect(tentativa['concluida'], 0);
    expect(tentativa['resultado'], isNull);
    final desempenho = await HistoricoRepository(banco).desempenhoPorTipo();
    expect(desempenho, hasLength(1));
    expect(desempenho.single.pontosObtidos, 0);
    expect(desempenho.single.pontosMaximos, 0);
    expect(desempenho.single.proporcao, 0);
    expect(await HistoricoRepository(banco).listarConcluidas(), isEmpty);
  });

  test(
    'ignora chamadas duplicadas enquanto uma operação está pendente',
    () async {
      final banco = await abrirBancoDeTeste();
      addTearDown(banco.close);
      final dados = await carregarDados(banco);
      final provider = criarProvider(banco);
      addTearDown(provider.dispose);

      await provider.iniciar(
        usuarioId: dados.usuarioId,
        cenarioId: dados.cenarioId,
      );
      final escolha = provider.escolher(provider.opcoesExibidas.first);
      final escolhaDuplicada = provider.escolher(provider.opcoesExibidas.first);
      await Future.wait([escolha, escolhaDuplicada]);
      expect(provider.escolhidas, hasLength(1));
      expect(await banco.query('escolha'), hasLength(1));

      final avancar = provider.avancar();
      final avancarDuplicado = provider.avancar();
      await Future.wait([avancar, avancarDuplicado]);
      expect(provider.fase, FaseTreino.conversa);
      expect(provider.numeroEtapa, 2);

      final sair = provider.sair();
      final sairDuplicado = provider.sair();
      await Future.wait([sair, sairDuplicado]);
      expect(provider.fase, FaseTreino.inativo);
      final tentativa = (await banco.query('tentativa')).single;
      expect(tentativa['concluida'], 0);
      expect(tentativa['resultado'], isNull);
    },
  );

  test('embaralha as opções da etapa em execuções com semente fixa', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final dados = await carregarDados(banco);
    final provider = criarProvider(banco, random: Random(1234));
    addTearDown(provider.dispose);
    final posicoesAdequadas = <int>{};

    for (var execucao = 0; execucao < 8; execucao++) {
      await provider.iniciar(
        usuarioId: dados.usuarioId,
        cenarioId: dados.cenarioId,
      );
      posicoesAdequadas.add(
        provider.opcoesExibidas.indexWhere((opcao) => opcao.pontos == 2),
      );
      await provider.sair();
    }

    expect(posicoesAdequadas.length, greaterThan(1));
  });

  test('cenário inexistente coloca o treino em erro', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final provider = criarProvider(banco);
    addTearDown(provider.dispose);

    await provider.iniciar(usuarioId: usuarioId, cenarioId: -1);

    expect(provider.fase, FaseTreino.erro);
    expect(provider.mensagemErro, 'Cenário não encontrado.');
  });
}
