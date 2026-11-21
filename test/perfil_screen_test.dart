import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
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

Future<void> _tocarVisivel(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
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

void main() {
  testWidgets('criar perfil sem campos opcionais usa valores padrão', (
    tester,
  ) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.byType(PerfilScreen));

    expect(find.text('Bem-vindo ao Escudo Pix'), findsOneWidget);
    expect(
      find.text(
        'Estas respostas são opcionais e ficam só neste celular. Não pedimos senha.',
      ),
      findsOneWidget,
    );

    await _tocarVisivel(tester, find.text('Começar'));
    await _pumpUntilFound(tester, find.text('Escudo Pix'));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    final usuario = await tester.runAsync(
      () async => (await banco.query('usuario')).single,
    );
    expect(usuario!['nome'], 'Visitante');
    expect(usuario['faixa_etaria'], isNull);
    expect(usuario['motivo'], isNull);
    expect(usuario['tamanho_fonte'], 0);
  });

  testWidgets('criar perfil com campos opcionais e faixa 70+ define fonte grande',
      (tester) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.byType(PerfilScreen));

    await tester.enterText(find.byType(TextField), 'Maria');
    await _tocarVisivel(tester, find.text('70 a 79 anos'));
    await _tocarVisivel(tester, find.text('Quero me prevenir de golpes'));
    await _tocarVisivel(tester, find.text('Começar'));
    await _pumpUntilFound(tester, find.byType(InicioScreen));
    await _pumpUntilFound(tester, find.text('Olá, Maria.'));

    final usuario = await tester.runAsync(
      () async => (await banco.query('usuario')).single,
    );
    expect(usuario!['nome'], 'Maria');
    expect(usuario['faixa_etaria'], 2);
    expect(usuario['motivo'], 0);
    expect(usuario['tamanho_fonte'], 1);
  });

  testWidgets('editar perfil salva alterações e mostra mensagem', (tester) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
      await banco.insert('usuario', {
        'nome': 'Ana',
        'faixa_etaria': null,
        'motivo': null,
        'tamanho_fonte': 0,
        'tema': 0,
        'lembretes': 0,
      });
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    await tester.tap(find.text('Perfil'));
    await _pumpUntilFound(tester, find.text('Salvar'));
    expect(find.byType(PerfilScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ana Paula');
    await _tocarVisivel(tester, find.text('60 a 69 anos'));
    await _tocarVisivel(
      tester,
      find.text('Já fui vítima de golpe e quero me proteger'),
    );
    await _tocarVisivel(tester, find.text('Salvar'));
    await _pumpUntilFound(tester, find.text('Perfil atualizado.'));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    final usuario = await tester.runAsync(
      () async => (await banco.query('usuario')).single,
    );
    expect(usuario!['nome'], 'Ana Paula');
    expect(usuario['faixa_etaria'], 1);
    expect(usuario['motivo'], 1);
  });

  testWidgets('perfil não apresenta overflow com escala de texto 1,5', (
    tester,
  ) async {
    _configurarTela(tester, escalaTexto: 1.5);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.byType(PerfilScreen));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
