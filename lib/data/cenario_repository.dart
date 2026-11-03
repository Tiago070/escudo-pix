import 'package:sqflite/sqflite.dart';

import '../models/cenario.dart';
import '../models/cenario_completo.dart';
import '../models/cenario_resumo.dart';
import '../models/mensagem.dart';
import '../models/mensagem_com_opcoes.dart';
import '../models/opcao.dart';
import '../models/sinal_alerta.dart';
import '../models/tipo_golpe.dart';

class CenarioRepository {
  const CenarioRepository(this.banco);

  final Database banco;

  Future<Map<String, List<CenarioResumo>>> listarPorTema({
    required int? usuarioId,
  }) async {
    final registros = await banco.rawQuery(
      '''
      SELECT
        cenario.id AS id,
        tipo_golpe.tema AS tema,
        cenario.titulo AS titulo,
        CASE WHEN EXISTS (
          SELECT 1
          FROM tentativa
          WHERE tentativa.cenario_id = cenario.id
            AND tentativa.usuario_id = ?
            AND tentativa.concluida = 1
        ) THEN 1 ELSE 0 END AS concluido
      FROM cenario
      INNER JOIN tipo_golpe ON tipo_golpe.id = cenario.tipo_golpe_id
      ORDER BY tipo_golpe.tema, cenario.titulo
    ''',
      [usuarioId],
    );
    final porTema = <String, List<CenarioResumo>>{};
    for (final registro in registros) {
      final tema = registro['tema'] as String;
      porTema
          .putIfAbsent(tema, () => <CenarioResumo>[])
          .add(
            CenarioResumo(
              id: registro['id'] as int,
              titulo: registro['titulo'] as String,
              concluido: (registro['concluido'] as int) == 1,
            ),
          );
    }
    return porTema;
  }

  Future<CenarioCompleto?> carregarCompleto(int id) async {
    final cenarios = await banco.query(
      'cenario',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (cenarios.isEmpty) {
      return null;
    }

    final cenario = Cenario.fromMap(cenarios.first);
    final tipos = await banco.query(
      'tipo_golpe',
      where: 'id = ?',
      whereArgs: [cenario.tipoGolpeId],
      limit: 1,
    );
    final tipoGolpe = TipoGolpe.fromMap(tipos.single);

    final mensagensMap = await banco.query(
      'mensagem',
      where: 'cenario_id = ?',
      whereArgs: [id],
      orderBy: 'ordem',
    );
    final mensagens = <MensagemComOpcoes>[];
    for (final mensagemMap in mensagensMap) {
      final mensagem = Mensagem.fromMap(mensagemMap);
      final opcoesMap = await banco.query(
        'opcao',
        where: 'mensagem_id = ?',
        whereArgs: [mensagem.id],
        orderBy: 'id',
      );
      mensagens.add(
        MensagemComOpcoes(
          mensagem: mensagem,
          opcoes: opcoesMap.map(Opcao.fromMap).toList(),
        ),
      );
    }

    final sinaisMap = await banco.rawQuery(
      '''
      SELECT sinal_alerta.*
      FROM sinal_alerta
      INNER JOIN cenario_sinal
        ON cenario_sinal.sinal_id = sinal_alerta.id
      WHERE cenario_sinal.cenario_id = ?
      ORDER BY sinal_alerta.id
      ''',
      [id],
    );

    return CenarioCompleto(
      cenario: cenario,
      tipoGolpe: tipoGolpe,
      mensagens: mensagens,
      sinais: sinaisMap.map(SinalAlerta.fromMap).toList(),
    );
  }
}
