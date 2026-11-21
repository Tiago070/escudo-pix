import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:escudo_pix/data/banco.dart';
import 'package:escudo_pix/data/historico_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
    await carregarCenariosDeTeste(banco);
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.update(
      'cenario',
      {'titulo': 'Título já existente'},
      where: 'id = ?',
      whereArgs: [cenarioId],
    );
    await carregarCenariosDeTeste(banco);

    expect(await banco.query('tipo_golpe'), hasLength(1));
    expect(await banco.query('sinal_alerta'), hasLength(3));
    expect(await banco.query('cenario'), hasLength(1));
    expect(await banco.query('mensagem'), hasLength(2));
    expect(await banco.query('opcao'), hasLength(6));
    expect(
      (await banco.query('cenario')).single['titulo'],
      'Título já existente',
    );
  });

  test(
    'acrescenta cenário e preserva tentativa concluída na recarga',
    () async {
      final banco = await abrirBancoDeTeste();
      addTearDown(banco.close);
      await carregarCenariosDeTeste(banco);

      final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
      final cenarioId = (await banco.query('cenario')).single['id'] as int;
      final repositorio = TentativaRepository(banco);
      final tentativaId = await repositorio.iniciar(
        usuarioId: usuarioId,
        cenarioId: cenarioId,
      );
      final mensagens = await banco.query(
        'mensagem',
        where: 'cenario_id = ?',
        whereArgs: [cenarioId],
        orderBy: 'ordem',
      );
      for (final mensagem in mensagens) {
        final opcoes = await banco.query(
          'opcao',
          where: 'mensagem_id = ? AND pontos = 2',
          whereArgs: [mensagem['id']],
          limit: 1,
        );
        await repositorio.registrarEscolha(
          tentativaId: tentativaId,
          opcaoId: opcoes.single['id'] as int,
        );
      }
      await repositorio.concluir(tentativaId: tentativaId);
      final tentativaAntes = (await banco.query(
        'tentativa',
        where: 'id = ?',
        whereArgs: [tentativaId],
      )).single;

      final dados = jsonDecode(
        await File('test/fixtures/cenarios_teste.json').readAsString(),
      ) as Map<String, dynamic>;
      final cenarioNovo = Map<String, dynamic>.from(
        dados['cenarios'].single as Map,
      );
      cenarioNovo['codigo'] = 'parente_urgente_02';
      cenarioNovo['titulo'] = 'Outro cenário de teste';
      dados['cenarios'] = [...dados['cenarios'] as List<dynamic>, cenarioNovo];
      await carregarCenariosDeTeste(
        banco,
        pacote: CenariosTesteBundle(conteudo: jsonEncode(dados)),
      );

      expect(await banco.query('tipo_golpe'), hasLength(1));
      expect(await banco.query('sinal_alerta'), hasLength(3));
      expect(await banco.query('cenario'), hasLength(2));
      expect(await banco.query('mensagem'), hasLength(4));
      expect(await banco.query('opcao'), hasLength(12));
      expect(await banco.query('cenario_sinal'), hasLength(6));
      expect(await banco.query('tentativa'), hasLength(1));
      expect(await banco.query('escolha'), hasLength(2));
      expect(
        (await banco.query(
          'cenario',
          where: 'codigo = ?',
          whereArgs: ['parente_urgente_02'],
        )),
        hasLength(1),
      );
      expect(
        (await banco.query(
          'tentativa',
          where: 'id = ?',
          whereArgs: [tentativaId],
        )).single,
        tentativaAntes,
      );
    },
  );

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
      banco.insert('usuario', {'nome': 'Pessoa', 'tamanho_fonte': 5}),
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

  test('migra banco versão 1 para versão 2 e repopula a carga inicial', () async {
    sqfliteFfiInit();
    final diretorio = await Directory.systemTemp.createTemp('escudo_pix_migracao');
    addTearDown(() async {
      if (await diretorio.exists()) {
        await diretorio.delete(recursive: true);
      }
    });
    final caminho = '${diretorio.path}${Platform.pathSeparator}migracao.db';

    final bancoAntigo = await databaseFactoryFfi.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: Banco.configurar,
        onCreate: (banco, versao) async {
          await banco.execute('''
            CREATE TABLE usuario (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL,
              tamanho_fonte INTEGER NOT NULL DEFAULT 0
                CHECK (tamanho_fonte BETWEEN 0 AND 2)
            )
          ''');
          await banco.execute('''
            CREATE TABLE tipo_golpe (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              codigo TEXT NOT NULL UNIQUE,
              nome TEXT NOT NULL,
              tema TEXT NOT NULL,
              descricao TEXT NOT NULL,
              orientacoes TEXT NOT NULL
            )
          ''');
          await banco.execute('''
            CREATE TABLE cenario (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              codigo TEXT NOT NULL UNIQUE,
              tipo_golpe_id INTEGER NOT NULL REFERENCES tipo_golpe(id),
              titulo TEXT NOT NULL,
              eh_legitimo INTEGER NOT NULL CHECK (eh_legitimo IN (0, 1)),
              dificuldade INTEGER NOT NULL DEFAULT 1,
              explicacao_final TEXT NOT NULL
            )
          ''');
          await banco.execute('''
            CREATE TABLE mensagem (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              cenario_id INTEGER NOT NULL
                REFERENCES cenario(id) ON DELETE CASCADE,
              ordem INTEGER NOT NULL,
              remetente TEXT NOT NULL,
              texto TEXT NOT NULL,
              UNIQUE (cenario_id, ordem)
            )
          ''');
          await banco.execute('''
            CREATE TABLE opcao (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              mensagem_id INTEGER NOT NULL
                REFERENCES mensagem(id) ON DELETE CASCADE,
              texto TEXT NOT NULL,
              pontos INTEGER NOT NULL CHECK (pontos BETWEEN 0 AND 2),
              critica INTEGER NOT NULL DEFAULT 0 CHECK (critica IN (0, 1)),
              consequencia TEXT NOT NULL,
              explicacao TEXT NOT NULL
            )
          ''');
          await banco.execute('''
            CREATE TABLE sinal_alerta (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              codigo TEXT NOT NULL UNIQUE,
              descricao TEXT NOT NULL
            )
          ''');
          await banco.execute('''
            CREATE TABLE cenario_sinal (
              cenario_id INTEGER NOT NULL
                REFERENCES cenario(id) ON DELETE CASCADE,
              sinal_id INTEGER NOT NULL REFERENCES sinal_alerta(id),
              PRIMARY KEY (cenario_id, sinal_id)
            )
          ''');
          await banco.execute('''
            CREATE TABLE tentativa (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              usuario_id INTEGER NOT NULL REFERENCES usuario(id),
              cenario_id INTEGER NOT NULL REFERENCES cenario(id),
              data TEXT NOT NULL,
              concluida INTEGER NOT NULL DEFAULT 0,
              pontos_obtidos INTEGER NOT NULL DEFAULT 0,
              pontos_maximos INTEGER NOT NULL DEFAULT 0,
              resultado INTEGER
                CHECK (resultado IS NULL OR resultado BETWEEN 0 AND 2)
            )
          ''');
          await banco.execute('''
            CREATE TABLE escolha (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              tentativa_id INTEGER NOT NULL
                REFERENCES tentativa(id) ON DELETE CASCADE,
              opcao_id INTEGER NOT NULL REFERENCES opcao(id)
            )
          ''');
        },
      ),
    );
    final tipoId = await bancoAntigo.insert('tipo_golpe', {
      'codigo': 'tipo_antigo',
      'nome': 'Tipo antigo',
      'tema': 'Tema antigo',
      'descricao': 'Descricao',
      'orientacoes': 'Orientacoes',
    });
    await bancoAntigo.insert('cenario', {
      'codigo': 'cenario_antigo',
      'tipo_golpe_id': tipoId,
      'titulo': 'Cenario antigo',
      'eh_legitimo': 0,
      'explicacao_final': 'Explicacao',
    });
    await bancoAntigo.insert('usuario', {'nome': 'Pessoa', 'tamanho_fonte': 1});
    await bancoAntigo.close();

    final banco = await databaseFactoryFfi.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: Banco.versao,
        onConfigure: Banco.configurar,
        onCreate: Banco.criarTabelas,
        onUpgrade: Banco.atualizarTabelas,
      ),
    );
    addTearDown(banco.close);

    final colunasUsuario = await banco.rawQuery('PRAGMA table_info(usuario)');
    final nomesColunas = colunasUsuario
        .map((coluna) => coluna['name'] as String)
        .toSet();
    expect(
      nomesColunas,
      containsAll([
        'tema',
        'lembretes',
        'faixa_etaria',
        'motivo',
      ]),
    );

    await carregarCenariosDeTeste(banco);
    expect(await banco.query('cenario'), isNotEmpty);
    expect(await banco.query('tipo_golpe'), isNotEmpty);
  });

  test('rejeita opção com 3 pontos e mensagem_id válido', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    final mensagemId = (await banco.query('mensagem')).first['id'] as int;

    await expectLater(
      banco.insert('opcao', {
        'mensagem_id': mensagemId,
        'texto': 'Opção inválida',
        'pontos': 3,
        'consequencia': 'Inválida',
        'explicacao': 'Inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('rejeita mensagem com cenario_id inexistente', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);

    await expectLater(
      banco.insert('mensagem', {
        'cenario_id': 999,
        'ordem': 1,
        'remetente': 'Pessoa',
        'texto': 'Mensagem inválida',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('desempenho ignora tentativas incompletas', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);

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
    await banco.insert('tipo_golpe', {
      'codigo': 'sem_tentativas',
      'nome': 'Sem tentativas',
      'tema': 'Tema sem tentativas',
      'descricao': 'Tipo sem tentativas concluídas.',
      'orientacoes': 'Continue com cuidado.',
    });

    final historico = HistoricoRepository(banco);
    final desempenho = await historico.desempenhoPorTipo();
    final tentativas = await historico.listarConcluidas();

    expect(desempenho, hasLength(2));
    final desempenhoComTentativas = desempenho.firstWhere(
      (tipo) => tipo.nome == 'Falso parente',
    );
    final desempenhoSemTentativas = desempenho.firstWhere(
      (tipo) => tipo.nome == 'Sem tentativas',
    );
    expect(desempenhoComTentativas.pontosObtidos, 5);
    expect(desempenhoComTentativas.pontosMaximos, 10);
    expect(desempenhoComTentativas.proporcao, 0.5);
    expect(desempenhoSemTentativas.pontosObtidos, 0);
    expect(desempenhoSemTentativas.pontosMaximos, 0);
    expect(desempenhoSemTentativas.proporcao, 0);
    expect(tentativas, hasLength(1));
    expect(tentativas.single.resultado, 1);
  });

  test('desempenho inclui tipo sem nenhuma tentativa', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await carregarCenariosDeTeste(banco);
    await banco.insert('tipo_golpe', {
      'codigo': 'sem_cenario',
      'nome': 'Outro tipo',
      'tema': 'Outro tema',
      'descricao': 'Tipo sem cenário.',
      'orientacoes': 'Confirme as informações.',
    });

    final desempenho = await HistoricoRepository(
      banco,
    ).desempenhoPorTipo();
    final tipo = desempenho.singleWhere(
      (entrada) => entrada.nome == 'Outro tipo',
    );

    expect(tipo.pontosObtidos, 0);
    expect(tipo.pontosMaximos, 0);
    expect(tipo.proporcao, 0);
  });
}
