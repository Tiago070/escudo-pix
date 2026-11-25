import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import '../core/app_theme.dart';
import '../data/cenario_repository.dart';
import '../models/cenario_resumo.dart';
import '../providers/treino_provider.dart';
import '../providers/usuario_provider.dart';
import '../widgets/botao_principal.dart';
import 'treino_screen.dart';

class CenariosScreen extends StatefulWidget {
  const CenariosScreen({super.key});

  @override
  State<CenariosScreen> createState() => _CenariosScreenState();
}

class _CenariosScreenState extends State<CenariosScreen> {
  late final CenarioRepository _cenarioRepository;
  late final int? _usuarioId;
  late Future<Map<String, List<CenarioResumo>>> _cenariosFuture;
  bool _abrindoTreino = false;

  @override
  void initState() {
    super.initState();
    _cenarioRepository = CenarioRepository(context.read<Database>());
    _usuarioId = context.read<UsuarioProvider>().usuario?.id;
    _cenariosFuture = _carregarCenarios();
  }

  Future<Map<String, List<CenarioResumo>>> _carregarCenarios() =>
      _cenarioRepository.listarPorTema(usuarioId: _usuarioId);

  void _tentarNovamente() {
    setState(() {
      _cenariosFuture = _carregarCenarios();
    });
  }

  Future<void> _abrirTreino(int cenarioId) async {
    if (_abrindoTreino) {
      return;
    }

    final usuarioId = _usuarioId;
    if (usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível identificar o perfil.')),
      );
      return;
    }

    final treino = context.read<TreinoProvider>();
    setState(() {
      _abrindoTreino = true;
    });

    try {
      await treino.iniciar(usuarioId: usuarioId, cenarioId: cenarioId);
      if (!mounted) {
        return;
      }

      if (treino.fase == FaseTreino.erro) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(treino.mensagemErro!)));
        await treino.sair();
        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const TreinoScreen()),
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _cenariosFuture = _carregarCenarios();
      });
    } finally {
      if (mounted) {
        setState(() {
          _abrindoTreino = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cenários')),
      body: FutureBuilder<Map<String, List<CenarioResumo>>>(
        future: _cenariosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando cenários',
              ),
            );
          }

          if (snapshot.hasError) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Não foi possível carregar os cenários.',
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

          final porTema = snapshot.data!;
          final cenarios = porTema.values.expand((lista) => lista).toList();
          final concluidos = cenarios
              .where((cenario) => cenario.concluido)
              .length;
          final total = cenarios.length;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  'Cenários',
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                Text(
                  '$concluidos de $total cenários concluídos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : concluidos / total,
                  minHeight: 12,
                  semanticsLabel: 'Progresso dos cenários',
                  semanticsValue:
                      '${total == 0 ? 0 : (100 * concluidos / total).round()}',
                ),
                if (porTema.isEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('Nenhum cenário disponível no momento.'),
                ],
                for (final entrada in porTema.entries) ...[
                  const SizedBox(height: 24),
                  Text(
                    entrada.key,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  for (final cenario in entrada.value) ...[
                    _LinhaCenario(
                      cenario: cenario,
                      onTap: _abrindoTreino
                          ? null
                          : () => _abrirTreino(cenario.id),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LinhaCenario extends StatelessWidget {
  const _LinhaCenario({required this.cenario, required this.onTap});

  final CenarioResumo cenario;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).extension<AppThemeColors>()!;
    final status = cenario.concluido ? 'Concluído' : 'Pendente';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 24,
                      color: cores.secundario,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cenario.titulo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right,
                      size: 28,
                      color: cores.secundario,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      cenario.concluido
                          ? Icons.check_circle_outline
                          : Icons.radio_button_unchecked,
                      color: cenario.concluido ? cores.ok : cores.secundario,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      status,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: cores.secundario),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
