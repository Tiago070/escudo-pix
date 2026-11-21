import 'package:sqflite/sqflite.dart';

import '../core/resultado_cenario.dart';

class TentativaRepository {
  const TentativaRepository(this.banco);

  final Database banco;

  Future<int> iniciar({
    required int usuarioId,
    required int cenarioId,
    DateTime? data,
  }) {
    return banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': (data ?? DateTime.now()).toIso8601String(),
    });
  }

  Future<void> registrarEscolha({
    required int tentativaId,
    required int opcaoId,
  }) async {
    await banco.transaction((transacao) async {
      final tentativas = await transacao.query(
        'tentativa',
        columns: ['cenario_id', 'concluida'],
        where: 'id = ?',
        whereArgs: [tentativaId],
        limit: 1,
      );
      if (tentativas.isEmpty) {
        throw StateError('Tentativa não encontrada.');
      }
      if (tentativas.first['concluida'] == 1) {
        throw StateError('Não é possível alterar uma tentativa concluída.');
      }

      final opcoes = await transacao.rawQuery(
        '''
        SELECT mensagem.id AS mensagem_id
        FROM opcao
        INNER JOIN mensagem ON mensagem.id = opcao.mensagem_id
        WHERE opcao.id = ? AND mensagem.cenario_id = ?
        ''',
        [opcaoId, tentativas.first['cenario_id']],
      );
      if (opcoes.isEmpty) {
        throw ArgumentError.value(opcaoId, 'opcaoId', 'Opção fora do cenário.');
      }

      final mensagemId = opcoes.first['mensagem_id'] as int;
      final escolhasExistentes = await transacao.rawQuery(
        '''
        SELECT escolha.id
        FROM escolha
        INNER JOIN opcao ON opcao.id = escolha.opcao_id
        WHERE escolha.tentativa_id = ? AND opcao.mensagem_id = ?
        LIMIT 1
        ''',
        [tentativaId, mensagemId],
      );
      if (escolhasExistentes.isNotEmpty) {
        throw StateError('Esta etapa já foi respondida.');
      }
      await transacao.insert('escolha', {
        'tentativa_id': tentativaId,
        'opcao_id': opcaoId,
      });
    });
  }

  Future<ResultadoCenario> concluir({required int tentativaId}) {
    return banco.transaction((transacao) async {
      final tentativas = await transacao.query(
        'tentativa',
        columns: ['cenario_id', 'concluida'],
        where: 'id = ?',
        whereArgs: [tentativaId],
        limit: 1,
      );
      if (tentativas.isEmpty) {
        throw StateError('Tentativa não encontrada.');
      }
      if (tentativas.first['concluida'] == 1) {
        throw StateError('A tentativa já foi concluída.');
      }
      final cenarioId = tentativas.first['cenario_id'] as int;
      final totais = await transacao.rawQuery(
        '''
        SELECT COUNT(*) AS etapas
        FROM mensagem
        WHERE cenario_id = ?
          AND EXISTS (
            SELECT 1 FROM opcao WHERE opcao.mensagem_id = mensagem.id
          )
        ''',
        [cenarioId],
      );
      final etapas = totais.first['etapas'] as int;
      final pontos = await transacao.rawQuery(
        '''
        SELECT COUNT(*) AS escolhas, COALESCE(SUM(opcao.pontos), 0) AS pontos
        FROM escolha
        INNER JOIN opcao ON opcao.id = escolha.opcao_id
        INNER JOIN mensagem ON mensagem.id = opcao.mensagem_id
        WHERE escolha.tentativa_id = ? AND mensagem.cenario_id = ?
        ''',
        [tentativaId, cenarioId],
      );
      final escolhas = pontos.first['escolhas'] as int;
      if (escolhas != etapas) {
        throw StateError('É necessário registrar uma escolha em cada etapa.');
      }

      final escolhasCriticas = await transacao.rawQuery(
        '''
        SELECT COUNT(*) AS escolhas_criticas
        FROM escolha
        INNER JOIN opcao ON opcao.id = escolha.opcao_id
        WHERE escolha.tentativa_id = ? AND opcao.critica = 1
        ''',
        [tentativaId],
      );
      final resultado = calcularResultado(
        pontosObtidos: pontos.first['pontos'] as int,
        etapas: etapas,
        houveEscolhaCritica:
            (escolhasCriticas.first['escolhas_criticas'] as int) > 0,
      );

      await transacao.update(
        'tentativa',
        {
          'concluida': 1,
          'pontos_obtidos': pontos.first['pontos'] as int,
          'pontos_maximos': etapas * 2,
          'resultado': resultado.valor,
        },
        where: 'id = ?',
        whereArgs: [tentativaId],
      );
      return resultado;
    });
  }

  Future<void> abandonar(int tentativaId) async {
    await banco.transaction((transacao) async {
      final tentativas = await transacao.query(
        'tentativa',
        columns: ['concluida'],
        where: 'id = ?',
        whereArgs: [tentativaId],
        limit: 1,
      );
      if (tentativas.isEmpty) {
        throw StateError('Tentativa não encontrada.');
      }
      if (tentativas.first['concluida'] == 1) {
        throw StateError('Não é possível abandonar uma tentativa concluída.');
      }
      await transacao.update(
        'tentativa',
        {'concluida': 0, 'resultado': null},
        where: 'id = ? AND concluida = 0',
        whereArgs: [tentativaId],
      );
    });
  }

  Future<bool> possuiTentativaIncompleta(int usuarioId) async {
    final linhas = await banco.query(
      'tentativa',
      columns: ['id'],
      where: 'usuario_id = ? AND concluida = 0',
      whereArgs: [usuarioId],
      limit: 1,
    );
    return linhas.isNotEmpty;
  }
}