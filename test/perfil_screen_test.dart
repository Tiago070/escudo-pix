import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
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
  testWidgets('primeira execução mostra o perfil rolável sem autofocus', (
    WidgetTester tester,
  ) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.text('Como podemos chamar você?'));

    expect(find.byType(PerfilScreen), findsOneWidget);
    expect(find.text('Bem-vindo ao Escudo Pix'), findsOneWidget);
    expect(
      find.text(
        'Aqui você treina, sem risco, como reconhecer mensagens de golpe. '
        'Nada do que aparece é real.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Não pedimos senha. Seus dados ficam só neste celular.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(find.byType(TextField)).autofocus, isFalse);
    expect(find.text('Começar'), findsOneWidget);
  });

  testWidgets('nome em branco cria o perfil Visitante', (
    WidgetTester tester,
  ) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.text('Como podemos chamar você?'));
    await tester.tap(find.text('Começar'));
    await _pumpUntilFound(tester, find.text('Cenários'));

    final nome = await tester.runAsync(
      () async => (await banco.query('usuario')).single['nome'],
    );
    expect(nome, 'Visitante');
    expect(find.byType(PerfilScreen), findsNothing);
  });

  testWidgets('usuário existente segue direto para as abas', (
    WidgetTester tester,
  ) async {
    late final Database banco;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
      await banco.insert('usuario', {'nome': 'Ana'});
    });
    addTearDown(banco.close);

    await tester.pumpWidget(MyApp(banco: banco));
    await _pumpUntilFound(tester, find.text('Cenários'));

    expect(find.byType(PerfilScreen), findsNothing);
    expect(find.byType(InicioScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
