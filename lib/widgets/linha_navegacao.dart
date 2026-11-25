import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

class LinhaNavegacao extends StatelessWidget {
  const LinhaNavegacao({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.icone,
    required this.onTap,
  });

  final String titulo;
  final String? subtitulo;
  final IconData? icone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).extension<AppThemeColors>()!;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (icone != null) ...[
                  Icon(icone, size: 28, color: cores.secundario),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        titulo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitulo!,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: cores.secundario),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Icon(
                    Icons.chevron_right,
                    size: 28,
                    color: cores.secundario,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
