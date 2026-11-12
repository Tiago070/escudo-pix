import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/resultado_cenario.dart';
import '../providers/treino_provider.dart';
import '../widgets/botao_principal.dart';

class ResumoScreen extends StatelessWidget {
  const ResumoScreen({super.key, required this.onVoltarAosCenarios});

  final VoidCallback onVoltarAosCenarios;

  @override
  Widget build(BuildContext context) {
    return Consumer<TreinoProvider>(
      builder: (context, treino, _) {
        final cenario = treino.cenario;
        final resultado = treino.resultado;
        if (cenario == null || resultado == null) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Carregando resumo',
            ),
          );
        }

        final cores = Theme.of(context).extension<AppThemeColors>()!;
        final (classificacao, icone, cor) = switch (resultado) {
          ResultadoCenario.adequado => (
            'Adequado',
            Icons.check_circle_outline,
            cores.ok,
          ),
          ResultadoCenario.parcial => (
            'Parcialmente adequado',
            Icons.warning_amber_outlined,
            cores.warn,
          ),
          ResultadoCenario.inadequado => (
            'Inadequado',
            Icons.cancel_outlined,
            cores.bad,
          ),
        };

        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Resumo do treino',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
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
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: cor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pontos: ${treino.pontosObtidos} de '
                        '${treino.pontosMaximos}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Classificação desta simulação',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cenario.cenario.ehLegitimo
                            ? 'Comunicação legítima'
                            : 'Golpe',
                      ),
                    ],
                  ),
                ),
              ),
              if (!cenario.cenario.ehLegitimo) ...[
                const SizedBox(height: 12),
                _CartaoTexto(
                  titulo: 'Sinais de alerta nesta conversa',
                  children: [
                    for (final sinal in cenario.sinais)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(child: Text(sinal.descricao)),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _CartaoTexto(
                  titulo: 'Numa situação real',
                  children: [
                    const Text(
                      'Esta orientação se baseia nos sinais desta simulação.',
                    ),
                    const SizedBox(height: 8),
                    Text(cenario.cenario.explicacaoFinal),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 12),
                _CartaoTexto(
                  titulo: 'Por que esta mensagem é confiável',
                  children: [
                    const Text(
                      'Esta explicação se refere somente à mensagem desta '
                      'simulação.',
                    ),
                    const SizedBox(height: 8),
                    Text(cenario.cenario.explicacaoFinal),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              BotaoPrincipal(
                texto: 'Voltar aos cenários',
                onPressed: onVoltarAosCenarios,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => unawaited(treino.refazer()),
                  child: const Text('Refazer este cenário'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CartaoTexto extends StatelessWidget {
  const _CartaoTexto({required this.titulo, required this.children});

  final String titulo;
  final List<Widget> children;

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
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
