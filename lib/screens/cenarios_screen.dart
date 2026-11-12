import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/cenario_resumo.dart';
import '../providers/treino_provider.dart';
import '../providers/usuario_provider.dart';
import 'treino_screen.dart';

class CenariosScreen extends StatefulWidget {
  const CenariosScreen({super.key});

  @override
  State<CenariosScreen> createState() => _CenariosScreenState();
}

class _CenariosScreenState extends State<CenariosScreen> {
  TreinoProvider? _treinoProvider;
  String? _ultimaMensagemErroExibida;
  bool _carregamentoIniciado = false;
  bool _listaCarregada = false;
  bool _abrindoTreino = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregamentoIniciado) {
      return;
    }

    _carregamentoIniciado = true;
    final treino = context.read<TreinoProvider>();
    _treinoProvider = treino;
    treino.addListener(_aoAlterarTreino);

    final usuarioId = context.read<UsuarioProvider>().usuario?.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (usuarioId == null) {
        setState(() {
          _listaCarregada = true;
        });
        _mostrarSnackBar('Não foi possível identificar o perfil.');
      } else {
        unawaited(treino.carregarCenarios(usuarioId: usuarioId));
      }
    });
  }

  @override
  void dispose() {
    _treinoProvider?.removeListener(_aoAlterarTreino);
    super.dispose();
  }

  void _aoAlterarTreino() {
    final treino = _treinoProvider;
    if (!mounted || treino == null) {
      return;
    }

    if (!_listaCarregada &&
        treino.fase != FaseTreino.carregando &&
        (treino.fase == FaseTreino.inativo || treino.fase == FaseTreino.erro)) {
      setState(() {
        _listaCarregada = true;
      });
    }

    if (treino.fase != FaseTreino.erro || treino.mensagemErro == null) {
      _ultimaMensagemErroExibida = null;
      return;
    }

    if (_abrindoTreino ||
        _ultimaMensagemErroExibida == treino.mensagemErro ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final mensagem = treino.mensagemErro!;
    _ultimaMensagemErroExibida = mensagem;
    _mostrarSnackBar(mensagem);
  }

  void _mostrarSnackBar(String mensagem) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    });
  }

  Future<void> _abrirTreino(int cenarioId) async {
    if (_abrindoTreino) {
      return;
    }

    final usuarioId = context.read<UsuarioProvider>().usuario?.id;
    if (usuarioId == null) {
      _mostrarSnackBar('Não foi possível identificar o perfil.');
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

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const TreinoScreen()),
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _abrindoTreino = false;
      });
      await treino.carregarCenarios(usuarioId: usuarioId);
    } finally {
      if (mounted && _abrindoTreino) {
        setState(() {
          _abrindoTreino = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TreinoProvider>(
      builder: (context, treino, _) {
        if (_abrindoTreino ||
            !_listaCarregada ||
            treino.fase == FaseTreino.carregando) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Carregando cenários',
            ),
          );
        }

        final porTema = treino.cenariosPorTema;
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
                style: Theme.of(context).textTheme.displaySmall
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
              if (treino.fase == FaseTreino.erro &&
                  treino.mensagemErro != null) ...[
                const SizedBox(height: 16),
                Text(treino.mensagemErro!),
              ],
              if (porTema.isEmpty && treino.fase != FaseTreino.erro) ...[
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
