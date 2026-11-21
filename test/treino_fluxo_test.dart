import 'dart:io';
import 'dart:math';

import 'package:escudo_pix/core/resultado_cenario.dart';
import 'package:escudo_pix/data/historico_repository.dart';
import 'package:escudo_pix/main.dart';
import 'package:escudo_pix/screens/cenarios_screen.dart';
import 'package:escudo_pix/screens/conversa_screen.dart';
import 'package:escudo_pix/screens/feedback_screen.dart';
import 'package:escudo_pix/screens/perfil_screen.dart';
import 'package:escudo_pix/screens/resumo_screen.dart';
import 'package:escudo_pix/screens/treino_screen.dart';
import 'package:escudo_pix/widgets/selo_treino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

const _opcaoAdequadaEtapa1 =
    'Ligar para o número antigo do familiar, ou para outro parente, '
    'para confirmar.';
const _opcaoAdequadaEtapa2 =
    'Não enviar dinheiro e confirmar o pedido por um contato conhecido.';

Future<Database> _criarBanco(WidgetTester tester, {String? nomeUsuario}) async {
  late final Database banco;
  await tester.runAsync(() async {
    banco = await abrirBancoDeTeste();
    await carregarCenariosDeTeste(banco);
    if (nomeUsuario != null) {
      await banco.insert('usuario', {'nome': nomeUsuario});
    }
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

Future<void> _aguardarDesaparecer(WidgetTester tester, Finder finder) async {
  for (
    var tentativa = 0;
    tentativa < 40 && finder.evaluate().isNotEmpty;
    tentativa++
  ) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
}

Future<void> _tocarVisivel(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
}

Future<void> _abrirListaCenarios(WidgetTester tester) async {
  await _tocarVisivel(tester, find.text('Treinar'));
  await _aguardarEncontrar(tester, find.byType(CenariosScreen));
  await _aguardarEncontrar(tester, find.text('Uma mensagem inesperada'));
  await tester.pumpAndSettle();
}

Future<void> _iniciarAplicativo(
  WidgetTester tester,
  Database banco, {
  int semente = 31,
  bool abrirLista = true,
}) async {
  await tester.pumpWidget(MyApp(banco: banco, random: Random(semente)));
  if (abrirLista) {
    await _aguardarEncontrar(tester, find.byType(InicioScreen));
    await _abrirListaCenarios(tester);
  } else {
    await _aguardarEncontrar(tester, find.byType(PerfilScreen));
  }
}

Future<void> _iniciarCenario(WidgetTester tester) async {
  final cenario = find.text('Uma mensagem inesperada');
  await _tocarVisivel(tester, cenario);
  await _aguardarEncontrar(tester, find.text('O que você faz?'));
  await tester.pumpAndSettle();
}

Future<void> _sairDoTreino(WidgetTester tester) async {
  await tester.tap(find.text('Sair do treino'));
  await tester.pumpAndSettle();
  expect(find.text('Sair do treino?'), findsOneWidget);
  _verificarTamanhoDosBotoes(tester);
  await tester.tap(find.text('Sair'));
  await _aguardarDesaparecer(tester, find.byType(TreinoScreen));
  await tester.pumpAndSettle();
  expect(find.byType(TreinoScreen), findsNothing);
}

void _verificarTamanhoDosBotoes(WidgetTester tester) {
  for (final tipo in [
    FilledButton,
    OutlinedButton,
    TextButton,
    ElevatedButton,
    IconButton,
  ]) {
    final botoes = find.byType(tipo);
    for (var indice = 0; indice < botoes.evaluate().length; indice++) {
      final tamanho = tester.getSize(botoes.at(indice));
      expect(tamanho.width, greaterThanOrEqualTo(48));
      expect(tamanho.height, greaterThanOrEqualTo(48));
    }
  }
}

bool _temAncestralClicavel(Element elemento) {
  var clicavel = false;
  elemento.visitAncestorElements((ancestral) {
    if (ancestral.widget is GestureDetector || ancestral.widget is InkWell) {
      clicavel = true;
      return false;
    }
    return true;
  });
  return clicavel;
}

void main() {
  testWidgets('CT14 percorre o treino e respeita acessibilidade e aviso', (
    tester,
  ) async {
    _configurarTela(tester, escalaTexto: 1.5);
    final banco = await _criarBanco(tester);
    addTearDown(banco.close);
    await _iniciarAplicativo(tester, banco, abrirLista: false);

    expect(find.byType(PerfilScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Lia');
    await _tocarVisivel(tester, find.text('Começar'));
    await _aguardarEncontrar(tester, find.byType(InicioScreen));
    await _abrirListaCenarios(tester);
    await _aguardarEncontrar(tester, find.text('0 de 1 cenários concluídos'));
    expect(find.text('Mensagens de pessoas conhecidas'), findsOneWidget);

    await _iniciarCenario(tester);
    expect(find.byType(ConversaScreen), findsOneWidget);
    expect(find.byType(SeloTreino), findsOneWidget);
    expect(
      find.text('Telefones e links deste treino não funcionam de verdade.'),
      findsOneWidget,
    );
    final mensagem = find.text(
      'Oi, sou eu. Troquei de telefone e estou com um problema. '
      'Você pode me ajudar?',
    );
    expect(mensagem, findsOneWidget);
    expect(_temAncestralClicavel(tester.element(mensagem)), isFalse);
    _verificarTamanhoDosBotoes(tester);
    expect(tester.takeException(), isNull);

    await _tocarVisivel(tester, find.text(_opcaoAdequadaEtapa1));
    await _aguardarEncontrar(tester, find.text('O que aconteceu'));
    expect(find.byType(FeedbackScreen), findsOneWidget);
    expect(find.byType(SeloTreino), findsOneWidget);
    expect(find.text('Etapa 1 de 2'), findsOneWidget);
    expect(find.text('Adequada'), findsOneWidget);
    expect(
      find.text(
        'Você confirma, por um contato que já conhece, '
        'se a mensagem é verdadeira.',
      ),
      findsOneWidget,
    );
    _verificarTamanhoDosBotoes(tester);
    expect(tester.takeException(), isNull);

    await _tocarVisivel(tester, find.text('Continuar'));
    await _aguardarEncontrar(tester, find.text('Etapa 2 de 2'));
    await tester.pumpAndSettle();
    expect(find.byType(ConversaScreen), findsOneWidget);
    expect(find.byType(SeloTreino), findsOneWidget);
    _verificarTamanhoDosBotoes(tester);
    for (final texto in [
      'Oi, sou eu. Troquei de telefone e estou com um problema. '
          'Você pode me ajudar?',
      _opcaoAdequadaEtapa1,
      'Preciso pagar uma conta agora. Pode enviar um valor? '
          'Depois explico tudo.',
    ]) {
      final mensagemDaConversa = find.text(texto);
      expect(mensagemDaConversa, findsOneWidget);
      expect(
        _temAncestralClicavel(tester.element(mensagemDaConversa)),
        isFalse,
      );
    }
    expect(tester.takeException(), isNull);

    await _tocarVisivel(tester, find.text(_opcaoAdequadaEtapa2));
    await _aguardarEncontrar(tester, find.text('Ver resumo'));
    expect(find.byType(FeedbackScreen), findsOneWidget);
    expect(find.byType(SeloTreino), findsOneWidget);
    _verificarTamanhoDosBotoes(tester);

    await _tocarVisivel(tester, find.text('Ver resumo'));
    await _aguardarEncontrar(tester, find.text('Resumo do treino'));
    expect(find.byType(ResumoScreen), findsOneWidget);
    expect(find.byType(SeloTreino), findsOneWidget);
    expect(find.text('Adequado'), findsOneWidget);
    expect(find.text('Pontos: 4 de 4'), findsOneWidget);
    expect(find.text('Classificação desta simulação'), findsOneWidget);
    expect(find.text('Golpe'), findsOneWidget);
    expect(find.text('Há um pedido inesperado de dinheiro.'), findsOneWidget);
    expect(find.text('Numa situação real'), findsOneWidget);
    expect(
      find.text(
        'Uma pessoa desconhecida pode estar fingindo ser um familiar. '
        'Confirme a identidade por um contato que você já conhece antes '
        'de enviar dinheiro.',
      ),
      findsOneWidget,
    );
    expect(
      File('pubspec.yaml').readAsStringSync().contains('url_launcher'),
      isFalse,
    );
    _verificarTamanhoDosBotoes(tester);
    expect(tester.takeException(), isNull);

    await _tocarVisivel(tester, find.text('Voltar aos cenários'));
    await _aguardarDesaparecer(tester, find.byType(TreinoScreen));
    await _aguardarEncontrar(tester, find.byType(CenariosScreen));
    await _aguardarEncontrar(tester, find.text('1 de 1 cenários concluídos'));
    expect(find.byType(TreinoScreen), findsNothing);

    final tentativas = await tester.runAsync(() => banco.query('tentativa'));
    expect(tentativas, hasLength(1));
    expect(tentativas!.single['concluida'], 1);
    expect(tentativas.single['resultado'], ResultadoCenario.adequado.valor);
    expect(tester.takeException(), isNull);
  }, semanticsEnabled: false);

  testWidgets('sair no meio grava tentativa incompleta fora do desempenho', (
    tester,
  ) async {
    _configurarTela(tester);
    final banco = await _criarBanco(tester, nomeUsuario: 'Lia');
    addTearDown(banco.close);
    await _iniciarAplicativo(tester, banco);
    await _iniciarCenario(tester);

    await _sairDoTreino(tester);

    final tentativas = await tester.runAsync(() => banco.query('tentativa'));
    expect(tentativas, hasLength(1));
    expect(tentativas!.single['concluida'], 0);
    expect(tentativas.single['resultado'], isNull);
    final desempenho = (await tester.runAsync(
      () => HistoricoRepository(banco).desempenhoPorTipo(),
    ))!;
    expect(desempenho, hasLength(1));
    expect(desempenho.single.pontosObtidos, 0);
    expect(desempenho.single.pontosMaximos, 0);
    expect(desempenho.single.proporcao, 0);
  }, semanticsEnabled: false);

  testWidgets('CT12, CT13 e CT15 mantém opções aleatórias e lista neutra', (
    tester,
  ) async {
    _configurarTela(tester);
    final banco = await _criarBanco(tester, nomeUsuario: 'Lia');
    addTearDown(banco.close);
    await _iniciarAplicativo(tester, banco, semente: 73);

    expect(find.text('Mensagens de pessoas conhecidas'), findsOneWidget);
    expect(find.text('Uma mensagem inesperada'), findsOneWidget);
    final textosDaLista = tester
        .widgetList<Text>(find.byType(Text))
        .map((texto) => texto.data ?? '')
        .join(' ')
        .toLowerCase();
    expect(textosDaLista, isNot(contains('golpe')));
    expect(textosDaLista, isNot(contains('legítim')));
    expect(textosDaLista, isNot(contains('falso parente')));

    final posicoesAdequadas = <int>{};
    final opcoesDaEtapa = [
      _opcaoAdequadaEtapa1,
      'Continuar a conversa sem compartilhar informações.',
      'Acreditar que é um familiar sem confirmar.',
    ];
    for (var exibicao = 0; exibicao < 8; exibicao++) {
      await _iniciarCenario(tester);
      expect(find.byType(SeloTreino), findsOneWidget);
      final ordenadas = [...opcoesDaEtapa]
        ..sort(
          (a, b) => tester
              .getTopLeft(find.text(a))
              .dy
              .compareTo(tester.getTopLeft(find.text(b)).dy),
        );
      posicoesAdequadas.add(ordenadas.indexOf(_opcaoAdequadaEtapa1));
      await _sairDoTreino(tester);
      await _aguardarEncontrar(tester, find.byType(CenariosScreen));
    }
    expect(posicoesAdequadas.length, greaterThan(1));
    expect(tester.takeException(), isNull);
  }, semanticsEnabled: false);
}
