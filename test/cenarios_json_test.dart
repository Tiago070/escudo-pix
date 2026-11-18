import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('valida referências e regras do JSON de cenários de produção', () async {
    final dados = jsonDecode(
      await File('assets/cenarios.json').readAsString(),
    ) as Map<String, dynamic>;
    final tipos = (dados['tipos_golpe'] as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final sinais = (dados['sinais_alerta'] as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final cenarios = (dados['cenarios'] as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final codigosTipos = tipos.map((tipo) => tipo['codigo']).toSet();
    final codigosSinais = sinais.map((sinal) => sinal['codigo']).toSet();

    expect(codigosTipos, hasLength(tipos.length));
    expect(codigosSinais, hasLength(sinais.length));
    expect(
      cenarios.map((cenario) => cenario['codigo']).toSet(),
      hasLength(cenarios.length),
    );

    for (final cenario in cenarios) {
      expect(
        codigosTipos,
        contains(cenario['tipo_golpe']),
        reason: 'Tipo ausente no cenário ${cenario['codigo']}',
      );
      final sinaisDoCenario = List<String>.from(cenario['sinais'] as List);
      expect(
        sinaisDoCenario,
        everyElement(isIn(codigosSinais)),
        reason: 'Sinal não cadastrado no cenário ${cenario['codigo']}',
      );

      final ehLegitimo = cenario['eh_legitimo'] == 1;
      final explicacaoFinal = cenario['explicacao_final'] as String;
      expect(explicacaoFinal.trim(), isNotEmpty);
      if (!ehLegitimo) {
        expect(
          sinaisDoCenario,
          isNotEmpty,
          reason: 'Golpe sem sinal de alerta: ${cenario['codigo']}',
        );
      }

      final mensagens = cenario['mensagens'] as List<dynamic>;
      for (final itemMensagem in mensagens) {
        final mensagem = Map<String, dynamic>.from(itemMensagem as Map);
        final opcoes = (mensagem['opcoes'] as List<dynamic>)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
        expect(
          opcoes.length,
          inInclusiveRange(2, 4),
          reason:
              'Quantidade de opções inválida no cenário ${cenario['codigo']}',
        );
        expect(
          opcoes.any((opcao) => opcao['pontos'] == 2),
          isTrue,
          reason: 'Etapa sem opção adequada no cenário ${cenario['codigo']}',
        );

        for (final opcao in opcoes) {
          expect(
            opcao['pontos'],
            isIn([0, 1, 2]),
            reason: 'Pontuação inválida no cenário ${cenario['codigo']}',
          );
          expect(
            opcao['critica'],
            isIn([0, 1]),
            reason: 'Valor crítica inválido no cenário ${cenario['codigo']}',
          );
          if (ehLegitimo) {
            expect(
              opcao['critica'],
              0,
              reason:
                  'Cenário legítimo com opção crítica: ${cenario['codigo']}',
            );
          }
        }
      }
    }

    for (final tipo in tipos) {
      expect(
        cenarios.any(
          (cenario) =>
              cenario['tipo_golpe'] == tipo['codigo'] &&
              cenario['eh_legitimo'] == 0 &&
              (cenario['sinais'] as List<dynamic>).isNotEmpty,
        ),
        isTrue,
        reason:
            'Tipo sem sinais de alerta em cenário de golpe: ${tipo['codigo']}',
      );
    }
  });
}
