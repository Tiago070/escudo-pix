import 'package:escudo_pix/core/app_theme.dart';
import 'package:escudo_pix/data/cenario_repository.dart';
import 'package:escudo_pix/data/historico_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';
import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/screens/historico_screen.dart';
import 'package:escudo_pix/screens/navegacao_screen.dart';
import 'package:escudo_pix/providers/treino_provider.dart';
import 'package:escudo_pix/providers/usuario_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<Database> _criarBanco({bool incluirTipoSemCenario = false}) async {
  final banco = await abrirBancoDeTeste();
  await carregarCenariosDeTeste(banco);
  if (incluirTipoSemCenario) {
    await banco.insert('tipo_golpe', {
      'codigo': 'tipo_sem_cenario',
      'nome': 'Tipo sem cenário',
      'tema': 'Mensagens sem treino',
      'descricao': 'Tipo sem cenário de teste.',
      'orientacoes': 'Confirme as informações.',
    });
  }
  return banco;
}

void _configurarTela(WidgetTester tester, {double escalaTexto = 1}) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = escalaTexto;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

Future<void> _abrirHistorico(WidgetTester tester, Database banco) async {
  await tester.pumpWidget(
    Provider<Database>.value(
      value: banco,
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HistoricoScreen(),
      ),
    ),
  );
  for (
    var tentativa = 0;
    tentativa < 40 &&
        find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
  await tester.pumpAndSettle();
}

Future<int> _concluirTentativa(Database banco) async {
  final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
  final cenarioId = (await banco.query('cenario')).single['id'] as int;
  final repositorio = TentativaRepository(banco);
  final tentativaId = await repositorio.iniciar(
    usuarioId: usuarioId,
    cenarioId: cenarioId,
    data: DateTime(2026, 2, 3, 4, 5),
  );
  final mensagens = await banco.query(
    'mensagem',
    where: 'cenario_id = ?',
    whereArgs: [cenarioId],
    orderBy: 'ordem',
  );

  for (final mensagem in mensagens) {
    final opcao = await banco.query(
      'opcao',
      where: 'mensagem_id = ? AND pontos = 2',
      whereArgs: [mensagem['id']],
      limit: 1,
    );
    await repositorio.registrarEscolha(
      tentativaId: tentativaId,
      opcaoId: opcao.single['id'] as int,
    );
  }

  await repositorio.concluir(tentativaId: tentativaId);
  return tentativaId;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sem tentativas mostra mensagem e todos os tipos sem treino', (
    tester,
  ) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco(incluirTipoSemCenario: true);
    });
    addTearDown(banco.close);

    await _abrirHistorico(tester, banco);

    expect(
      find.text(
        'Você ainda não concluiu nenhum treino. Escolha um cenário na aba '
        'Cenários.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sem treino ainda'), findsNWidgets(2));
    expect(find.text('Mensagens de pessoas conhecidas'), findsOneWidget);
    expect(find.text('Mensagens sem treino'), findsOneWidget);
  });

  testWidgets('exibe cenário, data, resultado e desempenho após concluir', (
    tester,
  ) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await tester.runAsync(() => _concluirTentativa(banco));

    await _abrirHistorico(tester, banco);

    expect(find.text('Uma mensagem inesperada'), findsOneWidget);
    expect(find.text('03/02/2026 às 04:05'), findsOneWidget);
    expect(find.text('Adequado'), findsOneWidget);
    expect(find.text('100% dos pontos'), findsOneWidget);
    expect(find.text('4 de 4 pontos'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'Desempenho de .* por cento')),
      findsOneWidget,
    );
  }, semanticsEnabled: true);

  testWidgets('atualiza ao abrir a aba Histórico novamente', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<Database>.value(value: banco),
          ChangeNotifierProvider(
            create: (_) => UsuarioProvider(UsuarioRepository(banco)),
          ),
          ChangeNotifierProvider(
            create: (_) => TreinoProvider(
              CenarioRepository(banco),
              TentativaRepository(banco),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const NavegacaoScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Histórico'));
    await tester.pump();
    for (
      var tentativa = 0;
      tentativa < 40 &&
          find
              .text(
                'Você ainda não concluiu nenhum treino. Escolha um cenário '
                'na aba Cenários.',
              )
              .evaluate()
              .isEmpty;
      tentativa++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }

    await tester.tap(find.text('Cenários'));
    await tester.pump();

    await tester.runAsync(() => _concluirTentativa(banco));
    await tester.tap(find.text('Histórico'));
    await tester.pump();
    for (
      var tentativa = 0;
      tentativa < 40 && find.text('100% dos pontos').evaluate().isEmpty;
      tentativa++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }

    expect(find.text('Uma mensagem inesperada'), findsOneWidget);
    expect(find.text('100% dos pontos'), findsOneWidget);
  });

  testWidgets('não apresenta overflow com texto ampliado', (tester) async {
    _configurarTela(tester, escalaTexto: 1.5);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);

    await _abrirHistorico(tester, banco);

    expect(find.text('Seu histórico'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('não lista tentativa incompleta', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await tester.runAsync(() async {
      final usuarioId = await banco.insert('usuario', {'nome': 'Pessoa'});
      final cenarioId = (await banco.query('cenario')).single['id'] as int;
      await TentativaRepository(banco)
          .iniciar(usuarioId: usuarioId, cenarioId: cenarioId);
    });

    await _abrirHistorico(tester, banco);

    expect(find.text('Uma mensagem inesperada'), findsNothing);
    expect(find.text('Sem treino ainda'), findsOneWidget);
    expect(
      find.text(
        'Você ainda não concluiu nenhum treino. Escolha um cenário na aba '
        'Cenários.',
      ),
      findsOneWidget,
    );
    expect(
      (await tester.runAsync(
        () => HistoricoRepository(banco).listarConcluidas(),
      ))!,
      isEmpty,
    );
  });
}
