import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/usuario_provider.dart';
import '../widgets/botao_principal.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final TextEditingController _nomeController = TextEditingController();
  bool _salvando = false;

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _criarPerfil() async {
    setState(() {
      _salvando = true;
    });

    try {
      await context.read<UsuarioProvider>().criar(_nomeController.text);
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Bem-vindo ao Escudo Pix',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aqui você treina, sem risco, como reconhecer mensagens '
                      'de golpe. Nada do que aparece é real.',
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Como podemos chamar você?',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nomeController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontSize: 20),
                      decoration: const InputDecoration(
                        hintText: 'Seu nome ou apelido',
                        hintStyle: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Não pedimos senha. Seus dados ficam só neste celular.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .extension<AppThemeColors>()
                            ?.secundario,
                      ),
                    ),
                    const SizedBox(height: 32),
                    BotaoPrincipal(
                      texto: 'Começar',
                      onPressed: _salvando ? null : _criarPerfil,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
