import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/ajuda_screen.dart';
import 'package:escudo_pix/screens/tamanho_fonte_screen.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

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

Future<Database> _criarBanco({int tamanhoFonte = 0}) async {
  final banco = await abrirBancoDeTeste();
  await carregarCenariosDeTeste(banco);
  await banco.insert('usuario', {
    'nome': 'Pessoa',
    'tamanho_fonte': tamanhoFonte,
  });
  return banco;
}

Future<void> _aguardarEncontrar(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 40 && finder.evaluate().isEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
}

Future<void> _abrirAplicativo(WidgetTester tester, Database banco) async {
  await tester.pumpWidget(MyApp(banco: banco));
  await _aguardarEncontrar(tester, find.byType(InicioScreen));
}

Future<void> _abrirAjuda(WidgetTester tester) async {
  final botaoAjuda = find.widgetWithText(OutlinedButton, 'Ajuda');
  await tester.ensureVisible(botaoAjuda);
  await tester.pumpAndSettle();
  await tester.tap(botaoAjuda);
  await _aguardarEncontrar(tester, find.text('Tamanho do texto'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a tela Ajuda abre a opção de tamanho do texto', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await _abrirAplicativo(tester, banco);

    await _abrirAjuda(tester);

    expect(find.byType(AjudaScreen), findsOneWidget);
    expect(find.text('Tamanho do texto'), findsOneWidget);
    expect(
      find.text('Escolha o tamanho que for melhor para você'),
      findsOneWidget,
    );
  });

  testWidgets('selecionar Grande atualiza a escala e grava no banco', (
    tester,
  ) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await _abrirAplicativo(tester, banco);
    await _abrirAjuda(tester);
    await tester.tap(find.text('Tamanho do texto'));
    await _aguardarEncontrar(tester, find.byType(TamanhoFonteScreen));

    final botoes = find.descendant(
      of: find.byType(TamanhoFonteScreen),
      matching: find.byType(OutlinedButton),
    );
    expect(botoes, findsNWidgets(5));
    for (var indice = 0; indice < botoes.evaluate().length; indice++) {
      expect(
        tester.getSize(botoes.at(indice)).height,
        greaterThanOrEqualTo(48),
      );
    }

    await tester.tap(find.text('Grande'));
    final exemplo = find.text('Este é um exemplo de como o texto aparece.');
    for (var tentativa = 0; tentativa < 40; tentativa++) {
      await tester.pump();
      if (MediaQuery.textScalerOf(tester.element(exemplo)).scale(18) == 22.5) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
    }

    expect(find.text('(escolhido)'), findsOneWidget);
    expect(MediaQuery.textScalerOf(tester.element(exemplo)).scale(18), 22.5);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    final tamanhoSalvo = await tester.runAsync(
      () async => (await banco.query('usuario')).single['tamanho_fonte'],
    );
    expect(tamanhoSalvo, 1);
  });

  testWidgets(
    'escala muito grande não causa overflow nas telas principais e no ajuste',
    (tester) async {
      _configurarTela(tester);
      late final Database banco;
      await tester.runAsync(() async {
        banco = await _criarBanco(tamanhoFonte: 2);
      });
      addTearDown(banco.close);
      await _abrirAplicativo(tester, banco);

      expect(tester.takeException(), isNull);

      final historico = find.widgetWithText(OutlinedButton, 'Histórico');
      await tester.ensureVisible(historico);
      await tester.pumpAndSettle();
      await tester.tap(historico);
      await _aguardarEncontrar(tester, find.text('Seu histórico'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await _aguardarEncontrar(tester, find.byType(InicioScreen));

      await _abrirAjuda(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Tamanho do texto'));
      await _aguardarEncontrar(tester, find.byType(TamanhoFonteScreen));
      expect(tester.takeException(), isNull);
    },
  );
}
