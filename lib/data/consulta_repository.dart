import 'package:sqflite/sqflite.dart';

import '../models/tipo_consulta.dart';

class ConsultaRepository {
  const ConsultaRepository(this.banco);

  final Database banco;

  Future<List<TipoConsulta>> listar() async {
    final registros = await banco.rawQuery('''
      SELECT
        tipo_golpe.id AS tipo,
        tipo_golpe.nome AS nome,
        tipo_golpe.tema AS tema,
        tipo_golpe.descricao AS descricao,
        tipo_golpe.orientacoes AS orientacoes,
        sinal_alerta.id AS sinal_id,
        sinal_alerta.descricao AS sinal_descricao
      FROM tipo_golpe
      LEFT JOIN cenario
        ON cenario.tipo_golpe_id = tipo_golpe.id
        AND cenario.eh_legitimo = 0
      LEFT JOIN cenario_sinal
        ON cenario_sinal.cenario_id = cenario.id
      LEFT JOIN sinal_alerta
        ON sinal_alerta.id = cenario_sinal.sinal_id
      ORDER BY tipo_golpe.id, sinal_alerta.id
    ''');

    final tipos = <int, Map<String, Object?>>{};
    final sinaisPorTipo = <int, List<String>>{};
    final idsSinaisPorTipo = <int, Set<int>>{};

    for (final registro in registros) {
      final tipo = registro['tipo'] as int;
      tipos.putIfAbsent(tipo, () => registro);
      sinaisPorTipo.putIfAbsent(tipo, () => <String>[]);
      idsSinaisPorTipo.putIfAbsent(tipo, () => <int>{});

      final sinalId = registro['sinal_id'] as int?;
      if (sinalId != null && idsSinaisPorTipo[tipo]!.add(sinalId)) {
        sinaisPorTipo[tipo]!.add(registro['sinal_descricao'] as String);
      }
    }

    return tipos.entries.map((entrada) {
      final registro = entrada.value;
      return TipoConsulta(
        tipo: entrada.key,
        nome: registro['nome'] as String,
        tema: registro['tema'] as String,
        descricao: registro['descricao'] as String,
        orientacoes: registro['orientacoes'] as String,
        sinaisAlerta: List.unmodifiable(sinaisPorTipo[entrada.key]!),
      );
    }).toList();
  }
}
