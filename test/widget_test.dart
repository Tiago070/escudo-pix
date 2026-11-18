import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/conversa_screen.dart';
import 'package:escudo_pix/screens/erro_inicializacao_screen.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';
import 'package:escudo_pix/screens/treino_screen.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 20 && finder.evaluate().isEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
}

Future<void> pumpUntilGone(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 20 && finder.evaluate().isNotEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('exibe as abas e permite alternar entre elas', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
      final usuarioId = await banco.insert('usuario', {'nome': 'Visitante'});
      final cenarioId = (await banco.query('cenario')).single['id'] as int;
      await banco.insert('tentativa', {
        'usuario_id': usuarioId,
        'cenario_id': cenarioId,
        'data': DateTime.utc(2026).toIso8601String(),
        'concluida': 1,
        'pontos_obtidos': 0,
        'pontos_maximos': 4,
        'resultado': 0,
      });
    });
    addTearDown(banco.close);
    await tester.pumpWidget(MyApp(banco: banco));
    await tester.pump();
    await pumpUntilFound(tester, find.text('1 de 1 cenários concluídos'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Cenários'), findsNWidgets(2));
    expect(find.byType(PerfilScreen), findsNothing);
    expect(find.text('1 de 1 cenários concluídos'), findsOneWidget);
    expect(find.text('Concluído'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Cenários').first))
          .scale(18),
      27,
    );

    final cenario = find.text('Uma mensagem inesperada');
    await tester.ensureVisible(cenario);
    await tester.pumpAndSettle();
    await tester.tap(cenario);
    await pumpUntilFound(tester, find.text('O que você faz?'));
    expect(find.byType(TreinoScreen), findsOneWidget);
    expect(find.byType(ConversaScreen), findsOneWidget);
    expect(find.text('Etapa 1 de 2'), findsOneWidget);
    expect(
      find.text('Telefones e links deste treino não funcionam de verdade.'),
      findsOneWidget,
    );

    final opcao = find.text(
      'Ligar para o número antigo do familiar, ou para outro parente, '
      'para confirmar.',
    );
    await tester.ensureVisible(opcao);
    await tester.pumpAndSettle();
    await tester.tap(opcao);
    await pumpUntilFound(tester, find.text('Continuar'));
    expect(find.text('Adequada'), findsOneWidget);
    expect(find.byType(ConversaScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sair do treino?'), findsOneWidget);
    expect(
      find.text('Seu progresso neste cenário não será contado.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Continuar treinando'));
    await tester.pumpAndSettle();
    expect(find.byType(ConversaScreen), findsNothing);
    expect(find.text('Continuar'), findsOneWidget);

    await tester.tap(find.text('Sair do treino'));
    await tester.pumpAndSettle();
    expect(find.text('Sair do treino?'), findsOneWidget);
    await tester.tap(find.text('Sair'));
    await pumpUntilGone(tester, find.byType(TreinoScreen));
    await tester.pumpAndSettle();
    await pumpUntilFound(tester, find.text('1 de 1 cenários concluídos'));
    expect(find.byType(TreinoScreen), findsNothing);
    final tentativas = await tester.runAsync(() => banco.query('tentativa'));
    expect(tentativas, hasLength(2));
    expect(
      tentativas!.where((tentativa) => tentativa['concluida'] == 0),
      hasLength(1),
    );

    await tester.tap(find.text('Histórico'));
    await pumpUntilFound(tester, find.text('Seu histórico'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('Seu histórico'), findsOneWidget);
    expect(find.text('Uma mensagem inesperada'), findsOneWidget);
    expect(find.text('Cenários'), findsOneWidget);
    expect(find.text('Ajuda'), findsOneWidget);

    await tester.tap(find.text('Cenários').last);
    await pumpUntilFound(tester, find.text('1 de 1 cenários concluídos'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Cenários'), findsNWidgets(2));
  }, semanticsEnabled: false);

  testWidgets('exibe mensagem quando os dados não podem ser abertos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ErroInicializacaoScreen());

    expect(
      find.text(
        'Não foi possível abrir os dados do aplicativo. '
        'Feche o aplicativo e abra de novo.',
      ),
      findsOneWidget,
    );
  });
}
