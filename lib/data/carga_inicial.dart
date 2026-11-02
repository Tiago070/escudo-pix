import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

class CargaInicial {
  CargaInicial(this.banco, {AssetBundle? pacote})
    : _pacote = pacote ?? rootBundle;

  final Database banco;
  final AssetBundle _pacote;

  Future<void> carregar() async {
    final conteudo = await _pacote.loadString('assets/cenarios.json');
    final dados = jsonDecode(conteudo) as Map<String, dynamic>;

    await banco.transaction((transacao) async {
      final tiposPorCodigo = <String, int>{};
      for (final item in dados['tipos_golpe'] as List<dynamic>) {
        final tipo = Map<String, dynamic>.from(item as Map);
        final codigo = tipo['codigo'] as String;
        var id = await _buscarId(transacao, 'tipo_golpe', codigo);
        id ??= await transacao.insert('tipo_golpe', tipo);
        tiposPorCodigo[codigo] = id;
      }

      final sinaisPorCodigo = <String, int>{};
      for (final item in dados['sinais_alerta'] as List<dynamic>) {
        final sinal = Map<String, dynamic>.from(item as Map);
        final codigo = sinal['codigo'] as String;
        var id = await _buscarId(transacao, 'sinal_alerta', codigo);
        id ??= await transacao.insert('sinal_alerta', sinal);
        sinaisPorCodigo[codigo] = id;
      }

      for (final item in dados['cenarios'] as List<dynamic>) {
        final cenario = Map<String, dynamic>.from(item as Map);
        final codigo = cenario['codigo'] as String;
        if (await _buscarId(transacao, 'cenario', codigo) != null) {
          continue;
        }

        final tipoCodigo = cenario.remove('tipo_golpe') as String;
        final tipoId = tiposPorCodigo[tipoCodigo];
        if (tipoId == null) {
          throw FormatException('Tipo de golpe não encontrado: $tipoCodigo');
        }
        cenario['tipo_golpe_id'] = tipoId;

        final sinais = List<String>.from(cenario.remove('sinais') as List);
        final mensagens =
            (cenario.remove('mensagens') as List<dynamic>)
                .map((mensagem) => Map<String, dynamic>.from(mensagem as Map))
                .toList();
        final cenarioId = await transacao.insert('cenario', cenario);

        for (final sinalCodigo in sinais) {
          final sinalId = sinaisPorCodigo[sinalCodigo];
          if (sinalId == null) {
            throw FormatException('Sinal de alerta não encontrado: $sinalCodigo');
          }
          await transacao.insert('cenario_sinal', {
            'cenario_id': cenarioId,
            'sinal_id': sinalId,
          });
        }

        for (final mensagem in mensagens) {
          final opcoes =
              (mensagem.remove('opcoes') as List<dynamic>)
                  .map((opcao) => Map<String, dynamic>.from(opcao as Map))
                  .toList();
          mensagem['cenario_id'] = cenarioId;
          final mensagemId = await transacao.insert('mensagem', mensagem);
          for (final opcao in opcoes) {
            opcao['mensagem_id'] = mensagemId;
            await transacao.insert('opcao', opcao);
          }
        }
      }
    });
  }

  Future<int?> _buscarId(
    DatabaseExecutor executor,
    String tabela,
    String codigo,
  ) async {
    final encontrados = await executor.query(
      tabela,
      columns: ['id'],
      where: 'codigo = ?',
      whereArgs: [codigo],
      limit: 1,
    );
    return encontrados.isEmpty ? null : encontrados.first['id'] as int;
  }
}
