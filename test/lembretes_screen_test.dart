import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/core/app_theme.dart';
import 'package:escudo_pix/data/cenario_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';
import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/providers/lembrete_provider.dart';
import 'package:escudo_pix/screens/lembretes_screen.dart';
import 'package:escudo_pix/services/lembrete_service.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

class ServicoLembreteFalso implements LembreteService {
  bool permissaoConcedida = true;

  @override
  Future<bool> solicitarPermissao() async => permissaoConcedida;

  @override
  Future<void> agendar(Frequencia frequencia, String texto) async {}

  @override
  Future<void> cancelar() async {}
}

Future<void> _aguardarTexto(WidgetTester tester, String texto) async {
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    if (find.text(texto).evaluate().isNotEmpty) {
      return;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('exibe alternância e opções de frequência ao ativar lembretes',
      (tester) async {
    late Database banco;
    late LembreteProvider provider;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
      final usuarioRepo = UsuarioRepository(banco);
      final usuarioId = await usuarioRepo.criar('Pessoa');
      provider = LembreteProvider(
        ServicoLembreteFalso(),
        usuarioRepo,
        TentativaRepository(banco),
        CenarioRepository(banco),
      );
      provider.sincronizar(await usuarioRepo.obter(id: usuarioId));
    });
    addTearDown(banco.close);

    await tester.pumpWidget(
      ChangeNotifierProvider<LembreteProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.claro,
          home: const LembretesScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Receber lembretes'), findsOneWidget);
    expect(find.text('Todo dia'), findsNothing);

    await tester.tap(find.byType(SwitchListTile));
    await _aguardarTexto(tester, 'Com que frequência?');

    expect(find.text('Com que frequência?'), findsOneWidget);
    expect(find.text('Todo dia'), findsOneWidget);
    expect(find.text('Toda semana'), findsOneWidget);
    expect(find.text('(escolhido)'), findsOneWidget);

    final botoes = tester
        .widgetList<OutlinedButton>(find.byType(OutlinedButton))
        .toList();
    expect(botoes, isNotEmpty);
    for (final botao in botoes) {
      final altura = botao.style?.minimumSize?.resolve({})?.height ?? 0;
      expect(altura, greaterThanOrEqualTo(56));
    }
  });

  testWidgets('mostra mensagem quando a permissão de notificação é negada',
      (tester) async {
    late Database banco;
    late LembreteProvider provider;
    await tester.runAsync(() async {
      banco = await abrirBancoDeTeste();
      await carregarCenariosDeTeste(banco);
      final usuarioRepo = UsuarioRepository(banco);
      final usuarioId = await usuarioRepo.criar('Pessoa');
      provider = LembreteProvider(
        ServicoLembreteFalso()..permissaoConcedida = false,
        usuarioRepo,
        TentativaRepository(banco),
        CenarioRepository(banco),
      );
      provider.sincronizar(await usuarioRepo.obter(id: usuarioId));
    });
    addTearDown(banco.close);

    await tester.pumpWidget(
      ChangeNotifierProvider<LembreteProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.claro,
          home: const LembretesScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(SwitchListTile));
    await _aguardarTexto(tester, LembreteProvider.mensagemPermissaoNegada);

    expect(
      find.text(LembreteProvider.mensagemPermissaoNegada),
      findsOneWidget,
    );
    expect(find.text('Todo dia'), findsNothing);
  });
}
