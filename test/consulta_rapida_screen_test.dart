import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/consulta_rapida_screen.dart';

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

Future<Database> _criarBanco() async {
  final banco = await abrirBancoDeTeste();
  await carregarCenariosDeTeste(banco);
  await banco.insert('usuario', {'nome': 'Pessoa'});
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

Future<void> _abrirConsulta(WidgetTester tester, Database banco) async {
  await tester.pumpWidget(MyApp(banco: banco));
  await _aguardarEncontrar(tester, find.byType(InicioScreen));
  final botaoAjuda = find.widgetWithText(OutlinedButton, 'Ajuda');
  await tester.ensureVisible(botaoAjuda);
  await tester.pumpAndSettle();
  await tester.tap(botaoAjuda);
  await _aguardarEncontrar(tester, find.text('Normal, grande ou muito grande'));
  final consulta = find.text('Consulta rápida');
  await tester.ensureVisible(consulta.last);
  await tester.pumpAndSettle();
  await tester.tap(consulta.last);
  await _aguardarEncontrar(tester, find.text('Falso parente'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('exibe o aviso, os sinais e as orientações da fixture', (
    tester,
  ) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);

    await _abrirConsulta(tester, banco);

    expect(find.byType(ConsultaRapidaScreen), findsOneWidget);
    expect(find.text('Consulta rápida'), findsWidgets);
    expect(
      find.text(
        'Este resumo mostra sinais comuns de golpes. Ele não confirma se uma '
        'mensagem real é golpe ou não.',
      ),
      findsOneWidget,
    );
    expect(find.text('Falso parente'), findsOneWidget);
    expect(
      find.text(
        'Mensagens fictícias de alguém que diz ser um familiar e pede ajuda.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sinais de alerta'), findsOneWidget);
    expect(
      find.text('A mensagem chega de um número que não está salvo.'),
      findsOneWidget,
    );
    expect(
      find.text('A pessoa diz que precisa de ajuda com urgência.'),
      findsOneWidget,
    );
    expect(find.text('Há um pedido inesperado de dinheiro.'), findsOneWidget);
    expect(find.text('O que fazer'), findsOneWidget);
    expect(
      find.text(
        'Confirme a identidade por um canal que você já conhece antes de '
        'fazer qualquer coisa.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('não ocorre overflow com escala de texto 1,5', (tester) async {
    _configurarTela(tester, escalaTexto: 1.5);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);

    await _abrirConsulta(tester, banco);

    expect(tester.takeException(), isNull);
  });

  testWidgets('os textos da consulta não são descendentes de áreas clicáveis', (
    tester,
  ) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);

    await _abrirConsulta(tester, banco);

    final textos = find.descendant(
      of: find.byType(ConsultaRapidaScreen),
      matching: find.byType(Text),
    );
    for (var indice = 0; indice < textos.evaluate().length; indice++) {
      final texto = textos.at(indice);
      expect(
        find.ancestor(of: texto, matching: find.byType(GestureDetector)),
        findsNothing,
        reason: 'Um texto da consulta tem GestureDetector como ancestral.',
      );
      expect(
        find.ancestor(of: texto, matching: find.byType(InkWell)),
        findsNothing,
        reason: 'Um texto da consulta tem InkWell como ancestral.',
      );
    }
  });
}
