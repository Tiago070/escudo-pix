import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:escudo_pix/data/banco.dart';
import 'package:escudo_pix/data/carga_inicial.dart';
import 'package:escudo_pix/data/historico_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
  });

  Future<Database> abrirBancoDeTeste() {
    return databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: Banco.versao,
        onConfigure: Banco.configurar,
        onCreate: Banco.criarTabelas,
      ),
    );
  }

  test('cria todas as tabelas do esquema', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    final tabelas = await banco.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final nomes = tabelas.map((tabela) => tabela['name']).toSet();

    expect(
      nomes,
      containsAll([
        'usuario',
        'tipo_golpe',
        'cenario',
        'mensagem',
        'opcao',
        'sinal_alerta',
        'cenario_sinal',
        'tentativa',
        'escolha',
      ]),
    );
  });

  test('a carga inicial é idempotente e preserva dados existentes', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final carga = CargaInicial(banco);

    await carga.carregar();
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.update(
      'cenario',
      {'titulo': 'Título já existente'},
      where: 'id = ?',
      whereArgs: [cenarioId],
    );
    await carga.carregar();

    expect(await banco.query('tipo_golpe'), hasLength(1));
    expect(await banco.query('sinal_alerta'), hasLength(3));
    expect(await banco.query('cenario'), hasLength(1));
    expect(await banco.query('mensagem'), hasLength(2));
    expect(await banco.query('opcao'), hasLength(6));
    expect((await banco.query('cenario')).single['titulo'], 'Título já existente');
  });

  test('rejeita violações de chave estrangeira e de CHECK', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    await expectLater(
      banco.insert('cenario', {
        'codigo': 'sem_tipo',
        'tipo_golpe_id': 999,
        'titulo': 'Inválido',
        'eh_legitimo': 0,
        'explicacao_final': 'Inválido',
      }),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      banco.insert('usuario', {'nome': 'Pessoa', 'tamanho_fonte': 3}),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      banco.insert('opcao', {
        'mensagem_id': 999,
        'texto': 'Inválida',
        'pontos': 3,
        'consequencia': 'Inválida',
        'explicacao': 'Inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('desempenho ignora tentativas incompletas', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();

    final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': '2026-01-01T10:00:00.000',
      'concluida': 1,
      'pontos_obtidos': 5,
      'pontos_maximos': 10,
      'resultado': 1,
    });
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': '2026-01-02T10:00:00.000',
      'pontos_obtidos': 99,
      'pontos_maximos': 100,
    });

    final historico = HistoricoRepository(banco);
    final desempenho = await historico.desempenhoPorTipo();
    final tentativas = await historico.listarConcluidas();

    expect(desempenho, hasLength(1));
    expect(desempenho.single.pontosObtidos, 5);
    expect(desempenho.single.pontosMaximos, 10);
    expect(desempenho.single.proporcao, 0.5);
    expect(tentativas, hasLength(1));
    expect(tentativas.single.resultado, 1);
  });
}
