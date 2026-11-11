import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class SeloTreino extends StatelessWidget {
  const SeloTreino({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).extension<AppThemeColors>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: cores.warn),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_outlined, color: cores.warn),
            const SizedBox(width: 8),
            Text(
              'Treino',
              style: TextStyle(
                color: cores.warn,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
