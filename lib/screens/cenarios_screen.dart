import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import '../data/cenario_repository.dart';
import '../data/usuario_repository.dart';
import '../models/cenario_resumo.dart';

class CenariosScreen extends StatefulWidget {
  const CenariosScreen({super.key});

  @override
  State<CenariosScreen> createState() => _CenariosScreenState();
}

class _CenariosScreenState extends State<CenariosScreen> {
  Future<Map<String, List<CenarioResumo>>>? _carregamento;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _carregamento ??= _carregarCenarios();
  }

  Future<Map<String, List<CenarioResumo>>> _carregarCenarios() async {
    final banco = context.read<Database>();
    final usuario = await UsuarioRepository(banco).obter();
    return CenarioRepository(banco).listarPorTema(usuarioId: usuario?.id);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Map<String, List<CenarioResumo>>>(
        future: _carregamento,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando cenários',
              ),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Não foi possível carregar os cenários.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final porTema = snapshot.data ?? {};
          final cenarios = porTema.values.expand((lista) => lista).toList();
          final concluidos = cenarios.where((cenario) => cenario.concluido).length;
          final total = cenarios.length;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Cenários',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '$concluidos de $total cenários concluídos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: total == 0 ? 0 : concluidos / total,
                minHeight: 12,
                semanticsLabel: 'Progresso dos cenários',
                semanticsValue: '$concluidos de $total concluídos',
              ),
              const SizedBox(height: 24),
              for (final entrada in porTema.entries) ...[
                Text(
                  entrada.key,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                for (final cenario in entrada.value)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: 64,
                    leading: Icon(
                      cenario.concluido
                          ? Icons.check_circle_outline
                          : Icons.radio_button_unchecked,
                      semanticLabel: cenario.concluido
                          ? 'Cenário concluído'
                          : 'Cenário não concluído',
                    ),
                    title: Text(cenario.titulo),
                    trailing: Text(
                      cenario.concluido ? 'Concluído' : 'Pendente',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}
