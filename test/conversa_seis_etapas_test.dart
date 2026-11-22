import 'dart:io';
import 'dart:math';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/cenarios_screen.dart';
import 'package:escudo_pix/screens/conversa_screen.dart';
import 'package:escudo_pix/screens/feedback_screen.dart';
import 'package:escudo_pix/screens/resumo_screen.dart';
import 'package:escudo_pix/screens/treino_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

void _configurarTela(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

Future<void> _aguardarEncontrar(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 80 && finder.evaluate().isEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
}

Future<void> _tocarVisivel(WidgetTester tester, Finder finder) async {
  await _aguardarEncontrar(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first, warnIfMissed: false);
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'cenário de 6 etapas mantém rolagem e saída visível sem overflow',
    (tester) async {
      _configurarTela(tester);
      late Database banco;
      final conteudo =
          File('test/fixtures/cenario_6_etapas.json').readAsStringSync();
      await tester.runAsync(() async {
        banco = await abrirBancoDeTeste();
        await carregarCenariosDeTeste(
          banco,
          pacote: CenariosTesteBundle(conteudo: conteudo),
        );
        await banco.insert('usuario', {'nome': 'Pessoa'});
      });
      addTearDown(banco.close);

      await tester.pumpWidget(MyApp(banco: banco, random: Random(7)));
      await _aguardarEncontrar(tester, find.byType(InicioScreen));
      await _tocarVisivel(tester, find.text('Treinar'));
      await _aguardarEncontrar(tester, find.byType(CenariosScreen));
      await _tocarVisivel(tester, find.text('Mensagem em seis etapas'));
      await _aguardarEncontrar(tester, find.byType(TreinoScreen));

      const opcoesAdequadas = <int, String>{
        1: 'Confirmar por um contato conhecido antes de continuar.',
        2: 'Pausar e confirmar a identidade por outro canal.',
        3: 'Perguntar por outro canal se o pedido e verdadeiro.',
        4: 'Manter a confirmacao por um contato que voce ja conhece.',
        5: 'Nao enviar e confirmar com alguem de confianca.',
        6: 'Encerrar e confirmar por um canal conhecido.',
      };

      for (var etapa = 1; etapa <= 6; etapa++) {
        await _aguardarEncontrar(tester, find.byType(ConversaScreen));
        expect(find.text('Etapa $etapa de 6'), findsOneWidget);
        expect(find.text('Sair do treino'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _tocarVisivel(tester, find.text(opcoesAdequadas[etapa]!));
        await _aguardarEncontrar(tester, find.byType(FeedbackScreen));
        expect(find.text('Sair do treino'), findsOneWidget);
        expect(tester.takeException(), isNull);

        final continuar = etapa < 6 ? 'Continuar' : 'Ver resumo';
        await _tocarVisivel(tester, find.text(continuar));
      }

      await _aguardarEncontrar(tester, find.byType(ResumoScreen));
      expect(find.text('Resumo do treino'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
