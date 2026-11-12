import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/treino_provider.dart';
import '../widgets/botao_principal.dart';
import '../widgets/selo_treino.dart';
import 'conversa_screen.dart';
import 'feedback_screen.dart';
import 'resumo_screen.dart';

class TreinoScreen extends StatefulWidget {
  const TreinoScreen({super.key});

  @override
  State<TreinoScreen> createState() => _TreinoScreenState();
}

class _TreinoScreenState extends State<TreinoScreen> {
  bool _permitirVoltar = false;
  bool _saidaEmAndamento = false;

  Future<void> _voltarAposResumo() async {
    setState(() {
      _saidaEmAndamento = true;
      _permitirVoltar = true;
    });

    final treino = context.read<TreinoProvider>();
    await treino.sair();
    if (!mounted) {
      return;
    }
    if (treino.fase == FaseTreino.erro) {
      setState(() {
        _permitirVoltar = false;
        _saidaEmAndamento = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            treino.mensagemErro ?? 'Não foi possível voltar aos cenários.',
          ),
        ),
      );
      return;
    }

    await WidgetsBinding.instance.endOfFrame;
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _solicitarSaida() async {
    if (_saidaEmAndamento) {
      return;
    }

    setState(() {
      _saidaEmAndamento = true;
    });

    try {
      final treino = context.read<TreinoProvider>();
      if (treino.fase != FaseTreino.resumo) {
        final confirmou = await _confirmarSaida();
        if (confirmou != true) {
          return;
        }
      }

      await treino.sair();
      if (!mounted) {
        return;
      }
      if (treino.fase == FaseTreino.erro) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              treino.mensagemErro ?? 'Não foi possível sair do treino.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _permitirVoltar = true;
      });
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _saidaEmAndamento = false;
        });
      }
    }
  }

  Future<bool?> _confirmarSaida() {
    return showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sair do treino?',
                style: Theme.of(contextoDialogo).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              const Text('Seu progresso neste cenário não será contado.'),
              const SizedBox(height: 24),
              BotaoPrincipal(
                texto: 'Continuar treinando',
                onPressed: () => Navigator.of(contextoDialogo).pop(false),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(contextoDialogo).pop(true),
                child: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: _permitirVoltar,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_solicitarSaida());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 56,
          titleSpacing: 16,
          title: const SeloTreino(),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _saidaEmAndamento
                        ? null
                        : () => unawaited(_solicitarSaida()),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Sair do treino'),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Consumer<TreinoProvider>(
            builder: (context, treino, _) {
              return switch (treino.fase) {
                FaseTreino.conversa => ConversaScreen(
                  key: ValueKey(treino.numeroEtapa),
                ),
                FaseTreino.feedback => const FeedbackScreen(),
                FaseTreino.resumo => ResumoScreen(
                  onVoltarAosCenarios: () => unawaited(_voltarAposResumo()),
                ),
                FaseTreino.erro => _PlaceholderTreino(
                  mensagem:
                      treino.mensagemErro ?? 'Não foi possível continuar.',
                ),
                FaseTreino.carregando || FaseTreino.inativo => const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Carregando treino',
                  ),
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTreino extends StatelessWidget {
  const _PlaceholderTreino({required this.mensagem});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(mensagem, textAlign: TextAlign.center),
      ),
    );
  }
}
