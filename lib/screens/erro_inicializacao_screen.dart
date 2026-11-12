import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

class ErroInicializacaoScreen extends StatelessWidget {
  const ErroInicializacaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Escudo Pix',
      theme: AppTheme.light,
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Não foi possível abrir os dados do aplicativo. '
                'Feche o aplicativo e abra de novo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
