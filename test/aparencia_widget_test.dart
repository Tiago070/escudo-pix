import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/core/app_theme.dart';
import 'package:escudo_pix/data/cenario_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';
import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/providers/aparencia_provider.dart';
import 'package:escudo_pix/providers/fonte_provider.dart';
import 'package:escudo_pix/providers/treino_provider.dart';
import 'package:escudo_pix/providers/usuario_provider.dart';
import 'package:escudo_pix/screens/ajuda_screen.dart';
import 'package:escudo_pix/screens/aparencia_screen.dart';
import 'package:escudo_pix/screens/cenarios_screen.dart';
import 'package:escudo_pix/screens/consulta_rapida_screen.dart';
import 'package:escudo_pix/screens/historico_screen.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';
import 'package:escudo_pix/screens/resumo_screen.dart';
import 'package:escudo_pix/screens/tamanho_fonte_screen.dart';
import 'package:escudo_pix/screens/treino_screen.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

Future<Database> _criarBanco({
  String nome = 'Pessoa',
  int tamanhoFonte = 0,
  int tema = 0,
}) async {
  final banco = await abrirBancoDeTeste();
  await carregarCenariosDeTeste(banco);
  await banco.insert('usuario', {
    'nome': nome,
    'tamanho_fonte': tamanhoFonte,
    'tema': tema,
    'lembretes': 0,
  });
  return banco;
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

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
}

Future<void> _abrirInicio(WidgetTester tester, Database banco) async {
  await tester.pumpWidget(MyApp(banco: banco));
  await _pumpUntilFound(tester, find.byType(InicioScreen));
  await tester.pumpAndSettle();
}

Future<void> _abrirAjuda(WidgetTester tester) async {
  final ajuda = find.widgetWithText(OutlinedButton, 'Ajuda');
  await tester.ensureVisible(ajuda);
  await tester.pumpAndSettle();
  await tester.tap(ajuda);
  await _pumpUntilFound(tester, find.text('Aparência'));
  await tester.pumpAndSettle();
}

Future<void> _abrirAparencia(WidgetTester tester) async {
  await tester.tap(find.text('Aparência'));
  await _pumpUntilFound(tester, find.byType(AparenciaScreen));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('escolher Escuro muda o brilho do tema', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await _abrirInicio(tester, banco);
    await _abrirAjuda(tester);
    await _abrirAparencia(tester);

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(find.byType(AparenciaScreen))).brightness,
        Brightness.dark);
  });

  testWidgets('escolher Alto contraste muda a cor de fundo', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await _abrirInicio(tester, banco);
    await _abrirAjuda(tester);
    await _abrirAparencia(tester);

    await tester.tap(find.text('Alto contraste'));
    await tester.pumpAndSettle();

    final contexto = tester.element(find.byType(AparenciaScreen));
    expect(Theme.of(contexto).scaffoldBackgroundColor, const Color(0xFFFFFFFF));
  });

  testWidgets('cinco níveis de tamanho de texto aparecem', (tester) async {
    _configurarTela(tester);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco();
    });
    addTearDown(banco.close);
    await _abrirInicio(tester, banco);
    await _abrirAjuda(tester);

    await tester.tap(find.text('Tamanho do texto'));
    await _pumpUntilFound(tester, find.byType(TamanhoFonteScreen));
    await tester.pumpAndSettle();

    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Grande'), findsOneWidget);
    expect(find.text('Muito grande'), findsOneWidget);
    expect(find.text('Extra grande'), findsOneWidget);
    expect(find.text('Máximo'), findsOneWidget);
  });

  testWidgets(
      'não há overflow em 2,0 em Perfil, Início, Cenários, Histórico, Ajuda, Tamanho do texto, Aparência e Consulta rápida',
      (tester) async {
    _configurarTela(tester, escalaTexto: 2.0);
    late final Database banco;
    await tester.runAsync(() async {
      banco = await _criarBanco(tamanhoFonte: 4, tema: 0);
    });
    addTearDown(banco.close);
    await _abrirInicio(tester, banco);
    expect(find.byType(InicioScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    final perfil = find.text('Perfil').first;
    await tester.ensureVisible(perfil);
    await tester.pumpAndSettle();
    await tester.tap(perfil, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(PerfilScreen));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    final treinar = find.text('Treinar');
    await tester.ensureVisible(treinar);
    await tester.pumpAndSettle();
    await tester.tap(treinar, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(CenariosScreen));
    await _pumpUntilFound(tester, find.text('Uma mensagem inesperada'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    final historico = find.widgetWithText(OutlinedButton, 'Histórico');
    await tester.ensureVisible(historico);
    await tester.pumpAndSettle();
    await tester.tap(historico, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(HistoricoScreen));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await _pumpUntilFound(tester, find.byType(InicioScreen));

    // Ajuda, Consulta rápida, Tamanho do texto e Aparência
    final ajuda = find.widgetWithText(OutlinedButton, 'Ajuda');
    await tester.ensureVisible(ajuda);
    await tester.pumpAndSettle();
    await tester.tap(ajuda, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(AjudaScreen));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final consulta = find.text('Consulta rápida');
    await tester.ensureVisible(consulta);
    await tester.pumpAndSettle();
    await tester.tap(consulta, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(ConsultaRapidaScreen));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await _pumpUntilFound(tester, find.byType(AjudaScreen));

    final tamanhoTexto = find.text('Tamanho do texto');
    await tester.ensureVisible(tamanhoTexto);
    await tester.pumpAndSettle();
    await tester.tap(tamanhoTexto, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(TamanhoFonteScreen));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await _pumpUntilFound(tester, find.byType(AjudaScreen));

    final aparencia = find.text('Aparência');
    await tester.ensureVisible(aparencia);
    await tester.pumpAndSettle();
    await tester.tap(aparencia, warnIfMissed: false);
    await _pumpUntilFound(tester, find.byType(AparenciaScreen));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, semanticsEnabled: false);
  testWidgets('não há overflow em 2,0 em Conversa, Feedback e Resumo',
      (tester) async {
    _configurarTela(tester, escalaTexto: 2.0);
    late final Database banco;
    late final TreinoProvider treino;
    late final UsuarioProvider usuario;
    late final FonteProvider fonte;
    late final AparenciaProvider aparencia;
    late final int cenarioId;
    await tester.runAsync(() async {
      banco = await _criarBanco(tamanhoFonte: 4, tema: 0);
      final usuarioRepo = UsuarioRepository(banco);
      usuario = UsuarioProvider(usuarioRepo);
      await usuario.carregar();
      final carregado = usuario.usuario;
      fonte = FonteProvider(usuarioRepo)..sincronizar(carregado);
      aparencia = AparenciaProvider(usuarioRepo)..sincronizar(carregado);
      treino = TreinoProvider(
        CenarioRepository(banco),
        TentativaRepository(banco),
        random: Random(31),
      );
      final linhas = await banco.query(
        'cenario',
        columns: ['id'],
        where: 'titulo = ?',
        whereArgs: ['Uma mensagem inesperada'],
        limit: 1,
      );
      cenarioId = linhas.single['id'] as int;
      await treino.iniciar(usuarioId: carregado!.id!, cenarioId: cenarioId);
    });
    addTearDown(() async {
      treino.dispose();
      await banco.close();
    });

    Future<void> pumpTreino() async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UsuarioProvider>.value(value: usuario),
            ChangeNotifierProvider<FonteProvider>.value(value: fonte),
            ChangeNotifierProvider<AparenciaProvider>.value(value: aparencia),
            ChangeNotifierProvider<TreinoProvider>.value(value: treino),
          ],
          child: MaterialApp(
            theme: AppTheme.claro,
            home: const TreinoScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    await pumpTreino();
    expect(treino.fase, FaseTreino.conversa);
    expect(find.text('O que você faz?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final primeira = treino.opcoesExibidas.first;
    await tester.runAsync(() => treino.escolher(primeira));
    await pumpTreino();
    expect(treino.fase, FaseTreino.feedback);
    expect(find.text('Continuar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.runAsync(() => treino.avancar());
    await pumpTreino();
    expect(treino.fase, FaseTreino.conversa);
    expect(find.text('Etapa 2 de 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final segunda = treino.opcoesExibidas.first;
    await tester.runAsync(() => treino.escolher(segunda));
    await pumpTreino();
    expect(treino.fase, FaseTreino.feedback);
    await tester.runAsync(() => treino.avancar());
    await pumpTreino();
    expect(treino.fase, FaseTreino.resumo);
    expect(find.byType(ResumoScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, semanticsEnabled: false);
}