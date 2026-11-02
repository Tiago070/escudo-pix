import 'package:flutter_test/flutter_test.dart';
import 'package:escudo_pix/data/carga_inicial.dart';
import 'package:escudo_pix/data/cenario_repository.dart';

import 'helpers/banco_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lista cenários por tema com seus IDs', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();

    final cenarios = await CenarioRepository(banco).listarPorTema();
    final resumos = cenarios['Mensagens de pessoas conhecidas']!;

    expect(resumos, hasLength(1));
    expect(resumos.single.id, greaterThan(0));
    expect(resumos.single.titulo, 'Uma mensagem inesperada');
  });

  test('carrega cenário completo com mensagens, opções e sinais', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();
    final cenarioId = (await banco.query('cenario')).single['id'] as int;

    final cenario = await CenarioRepository(banco).carregarCompleto(cenarioId);

    expect(cenario, isNotNull);
    expect(cenario!.mensagens, hasLength(2));
    expect(cenario.mensagens.map((mensagem) => mensagem.opcoes.length), [3, 3]);
    expect(cenario.sinais, hasLength(3));
  });

  test('retorna null para cenário inexistente', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    expect(await CenarioRepository(banco).carregarCompleto(999), isNull);
  });
}
