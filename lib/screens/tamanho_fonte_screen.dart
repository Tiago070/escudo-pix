import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/fonte_provider.dart';

class TamanhoFonteScreen extends StatelessWidget {
  const TamanhoFonteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fonte = context.watch<FonteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tamanho do texto', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Este é um exemplo de como o texto aparece.'),
              const SizedBox(height: 24),
              for (final escala in EscalaFonte.values) ...[
                _OpcaoEscala(
                  escala: escala,
                  escolhida: fonte.escala == escala,
                  onPressed: () => _definirEscala(context, escala),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _definirEscala(BuildContext context, EscalaFonte escala) async {
    final salvo = await context.read<FonteProvider>().definirEscala(escala);
    if (!context.mounted || salvo) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Não foi possível salvar. O tamanho foi mantido só por agora.',
        ),
      ),
    );
  }
}

class _OpcaoEscala extends StatelessWidget {
  const _OpcaoEscala({
    required this.escala,
    required this.escolhida,
    required this.onPressed,
  });

  final EscalaFonte escala;
  final bool escolhida;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corBorda = escolhida
        ? tema.colorScheme.primary
        : tema.colorScheme.outline;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: corBorda, width: escolhida ? 3 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_rotulo(escala)),
            if (escolhida) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: tema.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  const Flexible(child: Text('(escolhido)')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _rotulo(EscalaFonte escala) => switch (escala) {
    EscalaFonte.normal => 'Normal',
    EscalaFonte.grande => 'Grande',
    EscalaFonte.muitoGrande => 'Muito grande',
  };
}
