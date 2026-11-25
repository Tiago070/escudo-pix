import 'package:material_ui/material_ui.dart';

import '../widgets/linha_navegacao.dart';
import 'aparencia_screen.dart';
import 'consulta_rapida_screen.dart';
import 'lembretes_screen.dart';
import 'tamanho_fonte_screen.dart';

class AjudaScreen extends StatelessWidget {
  const AjudaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            LinhaNavegacao(
              icone: Icons.search,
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
              icone: Icons.format_size,
              titulo: 'Tamanho do texto',
              subtitulo: 'Escolha o tamanho que for melhor para você',
              onTap: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const TamanhoFonteScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            LinhaNavegacao(
              icone: Icons.contrast,
              titulo: 'Aparência',
              subtitulo: 'Claro, escuro ou alto contraste',
              onTap: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const AparenciaScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            LinhaNavegacao(
              icone: Icons.notifications_outlined,
              titulo: 'Lembretes',
              subtitulo: 'Avisos para treinar e terminar cenários',
              onTap: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const LembretesScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
