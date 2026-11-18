import 'package:sqflite/sqflite.dart';

import '../models/desempenho_tipo.dart';
import '../models/tentativa_historico.dart';

class HistoricoRepository {
  const HistoricoRepository(this.banco);

  final Database banco;

  Future<List<DesempenhoTipo>> desempenhoPorTipo() async {
    final registros = await banco.rawQuery('''
      SELECT
        tipo_golpe.id AS tipo_golpe_id,
        tipo_golpe.nome AS nome,
        tipo_golpe.tema AS tema,
        COALESCE(SUM(tentativa.pontos_obtidos), 0) AS pontos_obtidos,
        COALESCE(SUM(tentativa.pontos_maximos), 0) AS pontos_maximos
      FROM tipo_golpe
      LEFT JOIN cenario ON cenario.tipo_golpe_id = tipo_golpe.id
      LEFT JOIN tentativa ON tentativa.cenario_id = cenario.id
        AND tentativa.concluida = 1
      GROUP BY tipo_golpe.id, tipo_golpe.nome, tipo_golpe.tema
      ORDER BY tipo_golpe.nome
    ''');
    return registros
        .map(
          (registro) => DesempenhoTipo(
            tipoGolpeId: registro['tipo_golpe_id'] as int,
            nome: registro['nome'] as String,
            tema: registro['tema'] as String,
            pontosObtidos: registro['pontos_obtidos'] as int,
            pontosMaximos: registro['pontos_maximos'] as int,
          ),
        )
        .toList();
  }

  Future<List<TentativaHistorico>> listarConcluidas() async {
    final registros = await banco.rawQuery('''
      SELECT
        tentativa.id AS id,
        cenario.titulo AS titulo_cenario,
        tipo_golpe.nome AS nome_tipo_golpe,
        tipo_golpe.tema AS tema,
        tentativa.data AS data,
        tentativa.pontos_obtidos AS pontos_obtidos,
        tentativa.pontos_maximos AS pontos_maximos,
        tentativa.resultado AS resultado
      FROM tentativa
      INNER JOIN cenario ON cenario.id = tentativa.cenario_id
      INNER JOIN tipo_golpe ON tipo_golpe.id = cenario.tipo_golpe_id
      WHERE tentativa.concluida = 1
      ORDER BY tentativa.data DESC
    ''');
    return registros
        .map(
          (registro) => TentativaHistorico(
            id: registro['id'] as int,
            tituloCenario: registro['titulo_cenario'] as String,
            nomeTipoGolpe: registro['nome_tipo_golpe'] as String,
            tema: registro['tema'] as String,
            data: registro['data'] as String,
            pontosObtidos: registro['pontos_obtidos'] as int,
            pontosMaximos: registro['pontos_maximos'] as int,
            resultado: registro['resultado'] as int,
          ),
        )
        .toList();
  }
}
