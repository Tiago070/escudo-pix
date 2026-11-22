import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/data/cenario_repository.dart';
import 'package:escudo_pix/data/tentativa_repository.dart';
import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/providers/lembrete_provider.dart';
import 'package:escudo_pix/services/lembrete_service.dart';

import 'helpers/banco_teste.dart';
import 'helpers/cenarios_teste.dart';

class ServicoLembreteFalso implements LembreteService {
  bool permissaoConcedida = true;
  int solicitacoesPermissao = 0;
  int cancelamentos = 0;
  final List<({Frequencia frequencia, String texto})> agendamentos = [];

  @override
  Future<bool> solicitarPermissao() async {
    solicitacoesPermissao++;
    return permissaoConcedida;
  }

  @override
  Future<void> agendar(Frequencia frequencia, String texto) async {
    agendamentos.add((frequencia: frequencia, texto: texto));
  }

  @override
  Future<void> cancelar() async {
    cancelamentos++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<
      ({
        dynamic banco,
        int usuarioId,
        UsuarioRepository usuarioRepo,
        TentativaRepository tentativaRepo,
        CenarioRepository cenarioRepo,
      })> preparar({bool carregarCenarios = true}) async {
    final banco = await abrirBancoDeTeste();
    if (carregarCenarios) {
      await carregarCenariosDeTeste(banco);
    }
    final usuarioRepo = UsuarioRepository(banco);
    final usuarioId = await usuarioRepo.criar('Pessoa');
    return (
      banco: banco,
      usuarioId: usuarioId,
      usuarioRepo: usuarioRepo,
      tentativaRepo: TentativaRepository(banco),
      cenarioRepo: CenarioRepository(banco),
    );
  }

  test('liga os lembretes e solicita permissão', () async {
    final ctx = await preparar();
    addTearDown(() => ctx.banco.close());
    final servico = ServicoLembreteFalso();
    final provider = LembreteProvider(
      servico,
      ctx.usuarioRepo,
      ctx.tentativaRepo,
      ctx.cenarioRepo,
    );
    provider.sincronizar(await ctx.usuarioRepo.obter(id: ctx.usuarioId));

    final ok = await provider.definirFrequencia(1);

    expect(ok, isTrue);
    expect(servico.solicitacoesPermissao, 1);
    expect(provider.ativo, isTrue);
    expect(provider.frequencia, 1);
    expect((await ctx.usuarioRepo.obter(id: ctx.usuarioId))!.lembretes, 1);
  });

  test('permissão negada mantém os lembretes desligados', () async {
    final ctx = await preparar();
    addTearDown(() => ctx.banco.close());
    final servico = ServicoLembreteFalso()..permissaoConcedida = false;
    final provider = LembreteProvider(
      servico,
      ctx.usuarioRepo,
      ctx.tentativaRepo,
      ctx.cenarioRepo,
    );
    provider.sincronizar(await ctx.usuarioRepo.obter(id: ctx.usuarioId));

    final ok = await provider.definirFrequencia(1);

    expect(ok, isFalse);
    expect(provider.ativo, isFalse);
    expect(provider.frequencia, 0);
    expect(provider.mensagemPermissao, LembreteProvider.mensagemPermissaoNegada);
    expect((await ctx.usuarioRepo.obter(id: ctx.usuarioId))!.lembretes, 0);
  });

  test('agenda texto de tentativa incompleta e de cenário pendente', () async {
    final ctx = await preparar();
    addTearDown(() => ctx.banco.close());
    final servico = ServicoLembreteFalso();
    final provider = LembreteProvider(
      servico,
      ctx.usuarioRepo,
      ctx.tentativaRepo,
      ctx.cenarioRepo,
    );
    provider.sincronizar(await ctx.usuarioRepo.obter(id: ctx.usuarioId));
    await provider.definirFrequencia(1);
    await provider.aoVoltarPrimeiroPlano();

    final cenarios = await ctx.banco.query('cenario', columns: ['id'], limit: 1);
    final cenarioId = cenarios.first['id'] as int;

    await ctx.tentativaRepo.iniciar(
      usuarioId: ctx.usuarioId,
      cenarioId: cenarioId,
    );
    servico.agendamentos.clear();
    await provider.aoIrParaSegundoPlano();

    expect(servico.agendamentos, isNotEmpty);
    expect(
      servico.agendamentos.last.texto,
      'Você deixou um treino pela metade. Vamos terminar?',
    );
    expect(servico.agendamentos.last.frequencia, Frequencia.diaria);

    await ctx.banco.delete('tentativa');
    servico.agendamentos.clear();
    await provider.aoIrParaSegundoPlano();

    expect(servico.agendamentos, isNotEmpty);
    expect(
      servico.agendamentos.last.texto,
      'Ainda há cenários para treinar. Que tal fazer um agora?',
    );
  });

  test('cancela quando todos os cenários estão concluídos', () async {
    final ctx = await preparar();
    addTearDown(() => ctx.banco.close());
    final servico = ServicoLembreteFalso();
    final provider = LembreteProvider(
      servico,
      ctx.usuarioRepo,
      ctx.tentativaRepo,
      ctx.cenarioRepo,
    );
    provider.sincronizar(await ctx.usuarioRepo.obter(id: ctx.usuarioId));
    await provider.definirFrequencia(2);
    await provider.aoVoltarPrimeiroPlano();

    final cenarios = await ctx.banco.query('cenario', columns: ['id']);
    for (final linha in cenarios) {
      final cenarioId = linha['id'] as int;
      final tentativaId = await ctx.tentativaRepo.iniciar(
        usuarioId: ctx.usuarioId,
        cenarioId: cenarioId,
      );
      // Escolhe uma opção por etapa (maior pontuação) para concluir.
      final etapas = await ctx.banco.rawQuery('''
        SELECT mensagem.id AS mensagem_id,
               (SELECT opcao.id FROM opcao
                WHERE opcao.mensagem_id = mensagem.id
                ORDER BY opcao.pontos DESC, opcao.id
                LIMIT 1) AS opcao_id
        FROM mensagem
        WHERE mensagem.cenario_id = ?
        ORDER BY mensagem.ordem
      ''', [cenarioId]);
      for (final etapa in etapas) {
        await ctx.tentativaRepo.registrarEscolha(
          tentativaId: tentativaId,
          opcaoId: etapa['opcao_id'] as int,
        );
      }
      await ctx.tentativaRepo.concluir(tentativaId: tentativaId);
    }

    final cancelamentosAntes = servico.cancelamentos;
    await provider.aoIrParaSegundoPlano();

    expect(servico.cancelamentos, greaterThan(cancelamentosAntes));
    expect(
      servico.agendamentos.where((a) => a.texto.contains('cenários')).isEmpty,
      isTrue,
    );
  });
}