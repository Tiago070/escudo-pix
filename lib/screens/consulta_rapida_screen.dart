import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import '../data/consulta_repository.dart';
import '../models/tipo_consulta.dart';
import '../widgets/botao_principal.dart';

class ConsultaRapidaScreen extends StatefulWidget {
  const ConsultaRapidaScreen({super.key});

  @override
  State<ConsultaRapidaScreen> createState() => _ConsultaRapidaScreenState();
}

class _ConsultaRapidaScreenState extends State<ConsultaRapidaScreen> {
  late final ConsultaRepository _consultaRepository;
  late Future<List<TipoConsulta>> _consultaFuture;

  @override
  void initState() {
    super.initState();
    _consultaRepository = ConsultaRepository(context.read<Database>());
    _consultaFuture = _carregarConsulta();
  }

  Future<List<TipoConsulta>> _carregarConsulta() =>
      _consultaRepository.listar();

  void _tentarNovamente() {
    setState(() {
      _consultaFuture = _carregarConsulta();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TipoConsulta>>(
      future: _consultaFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Consulta rápida',
                style: TextStyle(fontSize: 18),
              ),
            ),
            body: const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando consulta rápida',
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Consulta rápida',
                style: TextStyle(fontSize: 18),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Não foi possível carregar a consulta rápida.',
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
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Consulta rápida',
              style: TextStyle(fontSize: 18),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Este resumo mostra sinais comuns de golpes. Ele não '
                      'confirma se uma mensagem real é golpe ou não.',
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                for (final tipo in snapshot.data!) ...[
                  _CartaoTipoConsulta(tipo: tipo),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CartaoTipoConsulta extends StatelessWidget {
  const _CartaoTipoConsulta({required this.tipo});

  final TipoConsulta tipo;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tipo.nome,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(tipo.descricao),
            const SizedBox(height: 16),
            Text(
              'Sinais de alerta',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (tipo.sinaisAlerta.isEmpty)
              const Text('Nenhum sinal de alerta cadastrado.')
            else
              for (final sinal in tipo.sinaisAlerta)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text(sinal)),
                    ],
                  ),
                ),
            const SizedBox(height: 10),
            Text(
              'O que fazer',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(tipo.orientacoes),
          ],
        ),
      ),
    );
  }
}
