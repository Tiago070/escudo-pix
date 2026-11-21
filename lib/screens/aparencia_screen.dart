import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/aparencia_provider.dart';

class AparenciaScreen extends StatelessWidget {
  const AparenciaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final aparencia = context.watch<AparenciaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aparência', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Escolha a aparência que for melhor para você. A mudança vale na hora.',
              ),
              const SizedBox(height: 24),
              for (final tema in TemaAparencia.values) ...[
                _OpcaoTema(
                  tema: tema,
                  escolhido: aparencia.tema == tema,
                  onPressed: () => _definirTema(context, tema),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _definirTema(BuildContext context, TemaAparencia tema) async {
    final salvo = await context.read<AparenciaProvider>().definirTema(tema);
    if (!context.mounted || salvo) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Não foi possível salvar. A aparência foi mantida só por agora.',
        ),
      ),
    );
  }
}

class _OpcaoTema extends StatelessWidget {
  const _OpcaoTema({
    required this.tema,
    required this.escolhido,
    required this.onPressed,
  });

  final TemaAparencia tema;
  final bool escolhido;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final temaVisual = Theme.of(context);
    final corBorda = escolhido
        ? temaVisual.colorScheme.primary
        : temaVisual.colorScheme.outline;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: corBorda, width: escolhido ? 3 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_rotulo(tema)),
            const SizedBox(height: 4),
            Text(_descricao(tema)),
            if (escolhido) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: temaVisual.colorScheme.primary,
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

  String _rotulo(TemaAparencia tema) => switch (tema) {
        TemaAparencia.claro => 'Claro',
        TemaAparencia.escuro => 'Escuro',
        TemaAparencia.altoContraste => 'Alto contraste',
      };

  String _descricao(TemaAparencia tema) => switch (tema) {
        TemaAparencia.claro => 'Fundo claro com as cores padrão.',
        TemaAparencia.escuro => 'Fundo escuro para usar com pouca luz.',
        TemaAparencia.altoContraste => 'Cores fortes para facilitar a leitura.',
      };
}
