import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/ajuda_screen.dart';
import 'package:escudo_pix/screens/cenarios_screen.dart';
import 'package:escudo_pix/screens/conversa_screen.dart';
import 'package:escudo_pix/screens/erro_inicializacao_screen.dart';
import 'package:escudo_pix/screens/historico_screen.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';
import 'package:escudo_pix/screens/treino_screen.dart';
import 'package:escudo_pix/widgets/logo_escudo_pix.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 40 && finder.evaluate().isEmpty;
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
    tentativa < 40 && finder.evaluate().isNotEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('inicio mostra elementos principais e navegação', (tester) async {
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
      await banco.insert('usuario', {
        'nome': 'Ana',
        'motivo': 0,
        'tamanho_fonte': 0,
        'tema': 0,
        'lembretes': 0,
      });
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await pumpUntilFound(tester, find.byType(InicioScreen));
    await tester.pumpAndSettle();

    expect(find.byType(LogoEscudoPix), findsOneWidget);
    expect(find.text('Escudo Pix'), findsOneWidget);
    expect(find.text('Olá, Ana.'), findsOneWidget);
    expect(
      find.text('Treine um pouco a cada dia para reconhecer sinais de golpe.'),
      findsOneWidget,
    );
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Treinar'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Histórico'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Ajuda'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await pumpUntilFound(tester, find.text('Salvar'));
    expect(find.byType(PerfilScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await pumpUntilFound(tester, find.byType(InicioScreen));

    await tester.ensureVisible(find.text('Treinar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Treinar'));
    await pumpUntilFound(tester, find.byType(CenariosScreen));
    await tester.tap(find.byType(BackButton));
    await pumpUntilFound(tester, find.byType(InicioScreen));

    final historico = find.widgetWithText(OutlinedButton, 'Histórico');
    await tester.ensureVisible(historico);
    await tester.pumpAndSettle();
    await tester.tap(historico);
    await pumpUntilFound(tester, find.byType(HistoricoScreen));
    await tester.tap(find.byType(BackButton));
    await pumpUntilFound(tester, find.byType(InicioScreen));

    final ajuda = find.widgetWithText(OutlinedButton, 'Ajuda');
    await tester.ensureVisible(ajuda);
    await tester.pumpAndSettle();
    await tester.tap(ajuda);
    await pumpUntilFound(tester, find.byType(AjudaScreen));
  });

  testWidgets('saudação do início varia conforme o motivo', (tester) async {
    final casos = <int?, String>{
      0: 'Treine um pouco a cada dia para reconhecer sinais de golpe.',
      1: 'Aqui você pratica com segurança. Nada do que aparece é real.',
      2: 'Experimente os cenários antes de ensinar outras pessoas.',
      3: 'Escolha um cenário e treine no seu ritmo.',
      4: 'Escolha um cenário e treine no seu ritmo.',
      null: 'Escolha um cenário e treine no seu ritmo.',
    };

    for (final caso in casos.entries) {
      late final Database banco;
      await tester.runAsync(() async {
        banco = await abrirBancoDeTeste();
        await carregarCenariosDeTeste(banco);
        await banco.insert('usuario', {
          'nome': 'Pessoa',
          'motivo': caso.key,
          'tamanho_fonte': 0,
          'tema': 0,
          'lembretes': 0,
        });
      });

      await tester.pumpWidget(MyApp(banco: banco));
      await pumpUntilFound(tester, find.text(caso.value));
      expect(find.text(caso.value), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(banco.close);
    }
  });

  testWidgets('fluxo básico de treino a partir do início', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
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
    await pumpUntilFound(tester, find.byType(InicioScreen));
    await tester.tap(find.text('Treinar'));
    await pumpUntilFound(tester, find.text('1 de 1 cenários concluídos'));

    final cenario = find.text('Uma mensagem inesperada');
    await tester.ensureVisible(cenario);
    await tester.pumpAndSettle();
    await tester.tap(cenario);
    await pumpUntilFound(tester, find.text('O que você faz?'));
    expect(find.byType(TreinoScreen), findsOneWidget);
    expect(find.byType(ConversaScreen), findsOneWidget);

    final opcao = find.text(
      'Ligar para o número antigo do familiar, ou para outro parente, '
      'para confirmar.',
    );
    await tester.ensureVisible(opcao);
    await tester.pumpAndSettle();
    await tester.tap(opcao);
    await pumpUntilFound(tester, find.text('Continuar'));
    expect(find.text('Adequada'), findsOneWidget);

    await tester.tap(find.text('Sair do treino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await pumpUntilGone(tester, find.byType(TreinoScreen));
    await pumpUntilFound(tester, find.byType(CenariosScreen));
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
