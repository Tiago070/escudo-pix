import 'package:sqflite/sqflite.dart';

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
      if (escolhasExistentes.isEmpty) {
        await transacao.insert('escolha', {
          'tentativa_id': tentativaId,
          'opcao_id': opcaoId,
        });
      } else {
        await transacao.update(
          'escolha',
          {'opcao_id': opcaoId},
          where: 'id = ?',
          whereArgs: [escolhasExistentes.first['id']],
        );
      }
    });
  }

  Future<void> concluir({
    required int tentativaId,
    required int resultado,
  }) async {
    if (resultado < 0 || resultado > 2) {
      throw ArgumentError.value(resultado, 'resultado');
    }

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

      await transacao.update(
        'tentativa',
        {
          'concluida': 1,
          'pontos_obtidos': pontos.first['pontos'] as int,
          'pontos_maximos': etapas * 2,
          'resultado': resultado,
        },
        where: 'id = ?',
        whereArgs: [tentativaId],
      );
    });
  }

  Future<void> abandonar(int tentativaId) async {
    final atualizadas = await banco.update(
      'tentativa',
      {'concluida': 0, 'resultado': null},
      where: 'id = ?',
      whereArgs: [tentativaId],
    );
    if (atualizadas == 0) {
      throw StateError('Tentativa não encontrada.');
    }
  }
}
