import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/resultado_cenario.dart';

class SeloResultado extends StatelessWidget {
  const SeloResultado({super.key, required this.resultado});

  final ResultadoCenario resultado;

  @override
  Widget build(BuildContext context) {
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

    return Row(
      children: [
        Icon(icone, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            classificacao,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: cor, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
