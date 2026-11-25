import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import '../core/formatar_data.dart';
import '../core/resultado_cenario.dart';
import '../data/historico_repository.dart';
import '../models/desempenho_tipo.dart';
import '../models/tentativa_historico.dart';
import '../widgets/botao_principal.dart';
import '../widgets/selo_resultado.dart';

typedef _DadosHistorico = ({
  List<DesempenhoTipo> desempenho,
  List<TentativaHistorico> tentativas,
});

class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  late final HistoricoRepository _historicoRepository;
  late Future<_DadosHistorico> _historicoFuture;

  @override
  void initState() {
    super.initState();
    _historicoRepository = HistoricoRepository(context.read<Database>());
    _historicoFuture = _carregarHistorico();
  }

  Future<_DadosHistorico> _carregarHistorico() async {
    final desempenho = await _historicoRepository.desempenhoPorTipo();
    final tentativas = await _historicoRepository.listarConcluidas();
    return (desempenho: desempenho, tentativas: tentativas);
  }

  void _tentarNovamente() {
    setState(() {
      _historicoFuture = _carregarHistorico();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: FutureBuilder<_DadosHistorico>(
        future: _historicoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando histórico',
              ),
            );
          }

          if (snapshot.hasError) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Não foi possível carregar o histórico.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    BotaoPrincipal(
                      texto: 'Tentar de novo',
                      onPressed: _tentarNovamente,
                    ),
                  ],
                ),
              ),
            );
          }

          final dados = snapshot.data!;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    const Icon(Icons.history, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Seu histórico',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _CartaoDesempenho(tipos: dados.desempenho),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Treinos concluídos',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (dados.tentativas.isEmpty)
                  const Text(
                    'Você ainda não concluiu nenhum treino. Escolha um cenário '
                    'na aba Cenários.',
                  )
                else
                  for (final tentativa in dados.tentativas) ...[
                    _LinhaTentativa(tentativa: tentativa),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CartaoDesempenho extends StatelessWidget {
  const _CartaoDesempenho({required this.tipos});

  final List<DesempenhoTipo> tipos;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.bar_chart, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Desempenho por tipo',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var indice = 0; indice < tipos.length; indice++) ...[
              if (indice > 0) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
              ],
              _LinhaDesempenho(tipo: tipos[indice]),
            ],
          ],
        ),
      ),
    );
  }
}

class _LinhaDesempenho extends StatelessWidget {
  const _LinhaDesempenho({required this.tipo});

  final DesempenhoTipo tipo;

  @override
  Widget build(BuildContext context) {
    final pontosMaximos = tipo.pontosMaximos;
    final percent = (tipo.proporcao * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tipo.tema, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        if (pontosMaximos == 0)
          const Text('Sem treino ainda')
        else ...[
          Text('$percent% dos pontos'),
          const SizedBox(height: 4),
          Text('${tipo.pontosObtidos} de $pontosMaximos pontos'),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: tipo.proporcao.clamp(0.0, 1.0),
            minHeight: 12,
            semanticsLabel: 'Desempenho de $percent por cento',
          ),
        ],
      ],
    );
  }
}

class _LinhaTentativa extends StatelessWidget {
  const _LinhaTentativa({required this.tentativa});

  final TentativaHistorico tentativa;

  @override
  Widget build(BuildContext context) {
    final resultado = ResultadoCenario.values.singleWhere(
      (valor) => valor.valor == tentativa.resultado,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.chat_bubble_outline, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tentativa.tituloCenario,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(tentativa.tema),
            const SizedBox(height: 6),
            Text(formatarData(tentativa.data)),
            const SizedBox(height: 8),
            SeloResultado(resultado: resultado),
          ],
        ),
      ),
    );
  }
}
