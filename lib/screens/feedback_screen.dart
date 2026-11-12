import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/treino_provider.dart';
import '../widgets/botao_principal.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TreinoProvider>(
      builder: (context, treino, _) {
        final opcao = treino.opcaoEscolhida;
        if (opcao == null) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Carregando feedback',
            ),
          );
        }

        final cores = Theme.of(context).extension<AppThemeColors>()!;
        final (classificacao, icone, cor) = switch (opcao.pontos) {
          2 => ('Adequada', Icons.check_circle_outline, cores.ok),
          1 => ('Parcial', Icons.warning_amber_outlined, cores.warn),
          _ => ('Inadequada', Icons.cancel_outlined, cores.bad),
        };
        final ultimaEtapa = treino.numeroEtapa == treino.totalEtapas;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Etapa ${treino.numeroEtapa} de ${treino.totalEtapas}',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: cores.secundario),
              ),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: 6, child: ColoredBox(color: cor)),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(icone, color: cor),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      classificacao,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: cor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(opcao.texto),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _CartaoExplicacao(
                titulo: 'O que aconteceu',
                texto: opcao.consequencia,
              ),
              const SizedBox(height: 12),
              _CartaoExplicacao(titulo: 'Por quê', texto: opcao.explicacao),
              const SizedBox(height: 24),
              BotaoPrincipal(
                texto: ultimaEtapa ? 'Ver resumo' : 'Continuar',
                onPressed: () =>
                    unawaited(context.read<TreinoProvider>().avancar()),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CartaoExplicacao extends StatelessWidget {
  const _CartaoExplicacao({required this.titulo, required this.texto});

  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(texto),
          ],
        ),
      ),
    );
  }
}
