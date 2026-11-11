import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/erro_inicializacao_screen.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';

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

void main() {
  testWidgets('exibe as abas e permite alternar entre elas', (
    WidgetTester tester,
  ) async {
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

    await tester.tap(find.text('Histórico'));
    await pumpUntilFound(tester, find.text('Esta tela será implementada.'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Histórico'), findsNWidgets(2));
    expect(find.text('Esta tela será implementada.'), findsOneWidget);
    expect(find.text('Cenários'), findsOneWidget);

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
