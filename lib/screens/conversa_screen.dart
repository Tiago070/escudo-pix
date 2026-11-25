import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/mensagem.dart';
import '../models/opcao.dart';
import '../providers/treino_provider.dart';

class ConversaScreen extends StatefulWidget {
  const ConversaScreen({super.key});

  @override
  State<ConversaScreen> createState() => _ConversaScreenState();
}

class _ConversaScreenState extends State<ConversaScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _mensagemAtualKey = GlobalKey();
  bool _rolagemAgendada = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _rolarParaMensagemAtual() {
    if (_rolagemAgendada) {
      return;
    }
    _rolagemAgendada = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contextoMensagem = _mensagemAtualKey.currentContext;
      if (!mounted || contextoMensagem == null) {
        return;
      }
      unawaited(
        Scrollable.ensureVisible(
          contextoMensagem,
          alignment: 0,
          duration: const Duration(milliseconds: 200),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TreinoProvider>(
      builder: (context, treino, _) {
        final cenario = treino.cenario;
        final mensagemAtual = treino.mensagemAtual;
        if (cenario == null || mensagemAtual == null) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Carregando conversa',
            ),
          );
        }

        _rolarParaMensagemAtual();
        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '💬 ${cenario.cenario.titulo}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Etapa ${treino.numeroEtapa} de ${treino.totalEtapas}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .extension<AppThemeColors>()!
                      .secundario,
                ),
              ),
              const SizedBox(height: 16),
              for (
                var indice = 0;
                indice < treino.numeroEtapa - 1;
                indice++
              ) ...[
                _MensagemEntrada(mensagem: cenario.mensagens[indice].mensagem),
                const SizedBox(height: 10),
                _MensagemSaida(opcao: treino.escolhidas[indice]),
                const SizedBox(height: 16),
              ],
              KeyedSubtree(
                key: _mensagemAtualKey,
                child: _MensagemEntrada(mensagem: mensagemAtual),
              ),
              const SizedBox(height: 24),
              Text(
                'O que você faz?',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              for (final opcao in treino.opcoesExibidas) ...[
                _BotaoOpcao(opcao: opcao),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              Text(
                'Telefones e links deste treino não funcionam de verdade.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .extension<AppThemeColors>()!
                      .secundario,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MensagemEntrada extends StatelessWidget {
  const _MensagemEntrada({required this.mensagem});

  final Mensagem mensagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).extension<AppThemeColors>()!;
    final larguraMaxima = MediaQuery.sizeOf(context).width * 0.82;

    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 4),
            child: Text(
              mensagem.remetente,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cores.secundario,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomPaint(
                size: const Size(8, 12),
                painter: _CaudaBolhaPainter(
                  cor: cores.balaoEntrada,
                  entrada: true,
                ),
              ),
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: larguraMaxima),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cores.balaoEntrada,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Text(mensagem.texto),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MensagemSaida extends StatelessWidget {
  const _MensagemSaida({required this.opcao});

  final Opcao opcao;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).extension<AppThemeColors>()!;
    final larguraMaxima = MediaQuery.sizeOf(context).width * 0.82;

    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: larguraMaxima),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cores.balaoSaida,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Text(opcao.texto),
                ),
              ),
            ),
          ),
          CustomPaint(
            size: const Size(8, 12),
            painter: _CaudaBolhaPainter(
              cor: cores.balaoSaida,
              entrada: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _CaudaBolhaPainter extends CustomPainter {
  const _CaudaBolhaPainter({required this.cor, required this.entrada});

  final Color cor;
  final bool entrada;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = cor
      ..style = PaintingStyle.fill;
    final path = Path();
    if (entrada) {
      path.moveTo(size.width, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, 0);
    } else {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, 0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CaudaBolhaPainter oldDelegate) =>
      oldDelegate.cor != cor || oldDelegate.entrada != entrada;
}

class _BotaoOpcao extends StatelessWidget {
  const _BotaoOpcao({required this.opcao});

  final Opcao opcao;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () =>
            unawaited(context.read<TreinoProvider>().escolher(opcao)),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        child: Text(opcao.texto, textAlign: TextAlign.left, softWrap: true),
      ),
    );
  }
}
