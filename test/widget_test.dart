import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/erro_inicializacao_screen.dart';

void main() {
  testWidgets('exibe as abas e permite alternar entre elas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Cenários'), findsNWidgets(2));
    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('Esta tela será implementada.'), findsOneWidget);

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
