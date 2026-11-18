import 'package:material_ui/material_ui.dart';

import '../widgets/linha_navegacao.dart';
import 'consulta_rapida_screen.dart';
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
            titulo: 'Consulta rápida',
            subtitulo: 'Sinais de alerta e o que fazer, por tipo de golpe',
            onTap: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const ConsultaRapidaScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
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
