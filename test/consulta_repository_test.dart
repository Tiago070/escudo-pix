import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/data/consulta_repository.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lista sinais de golpe distintos na ordem do catálogo', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);

    final consultas = await ConsultaRepository(banco).listar();

    expect(consultas, hasLength(1));
    expect(consultas.single.tipo, greaterThan(0));
    expect(consultas.single.nome, 'Falso parente');
    expect(consultas.single.sinaisAlerta, [
      'A mensagem chega de um número que não está salvo.',
      'A pessoa diz que precisa de ajuda com urgência.',
      'Há um pedido inesperado de dinheiro.',
    ]);
    expect(
      consultas.single.sinaisAlerta.toSet(),
      hasLength(consultas.single.sinaisAlerta.length),
    );
  });

  test('tipo sem sinais recebe uma lista vazia', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    await banco.insert('tipo_golpe', {
      'codigo': 'sem_cenario',
      'nome': 'Outro tipo',
      'tema': 'Outro tema',
      'descricao': 'Tipo sem cenário de golpe.',
      'orientacoes': 'Confirme as informações por um canal oficial.',
    });

    final consultas = await ConsultaRepository(banco).listar();

    expect(consultas, hasLength(2));
    expect(consultas.last.nome, 'Outro tipo');
    expect(consultas.last.sinaisAlerta, isEmpty);
  });
}
