import 'package:material_ui/material_ui.dart';

import '../widgets/linha_navegacao.dart';
import 'tamanho_fonte_screen.dart';

class AjudaScreen extends StatelessWidget {
  const AjudaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Ajuda',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          LinhaNavegacao(
            titulo: 'Tamanho do texto',
            subtitulo: 'Normal, grande ou muito grande',
            onTap: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const TamanhoFonteScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
