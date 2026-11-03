import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/data/carga_inicial.dart';
import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/erro_inicializacao_screen.dart';
import 'helpers/banco_teste.dart';

void main() {
  testWidgets('exibe as abas e permite alternar entre elas', (
    WidgetTester tester,
  ) async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    await CargaInicial(banco).carregar();
    final usuarioId = await banco.insert('usuario', {'nome': 'Visitante'});
    final cenarioId = (await banco.query('cenario')).single['id'] as int;
    await banco.insert('tentativa', {
      'usuario_id': usuarioId,
      'cenario_id': cenarioId,
      'data': DateTime.utc(2026).toIso8601String(),
      'concluida': 1,
    });

    await tester.pumpWidget(MyApp(banco: banco));
    await tester.pumpAndSettle();

    expect(find.text('Cenários'), findsNWidgets(2));
    expect(find.text('1 de 1 cenários concluídos'), findsOneWidget);
    expect(find.text('Concluído'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();

    expect(find.text('Histórico'), findsNWidgets(2));
    expect(find.text('Esta tela será implementada.'), findsOneWidget);
    expect(find.text('Cenários'), findsOneWidget);

    await tester.tap(find.text('Cenários').last);
    await tester.pumpAndSettle();

    expect(find.text('Cenários'), findsNWidgets(2));
  });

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
