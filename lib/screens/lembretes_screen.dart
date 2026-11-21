import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/lembrete_provider.dart';

class LembretesScreen extends StatelessWidget {
  const LembretesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lembretes = context.watch<LembreteProvider>();
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lembretes', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Escolha se deseja receber avisos para treinar e terminar cenários.',
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                title: const Text('Receber lembretes'),
                value: lembretes.ativo,
                onChanged: (ligado) async {
                  if (ligado) {
                    await context
                        .read<LembreteProvider>()
                        .definirFrequencia(1);
                  } else {
                    await context
                        .read<LembreteProvider>()
                        .definirFrequencia(0);
                  }
                },
              ),
              if (lembretes.mensagemPermissao != null) ...[
                const SizedBox(height: 12),
                Text(
                  lembretes.mensagemPermissao!,
                  style: tema.textTheme.bodyLarge?.copyWith(
                    color: tema.colorScheme.error,
                  ),
                ),
              ],
              if (lembretes.ativo) ...[
                const SizedBox(height: 24),
                const Text('Com que frequência?'),
                const SizedBox(height: 12),
                _OpcaoFrequencia(
                  titulo: 'Todo dia',
                  descricao: 'Um aviso todos os dias, às 10 horas.',
                  valor: 1,
                  escolhido: lembretes.frequencia == 1,
                  onPressed: () => context
                      .read<LembreteProvider>()
                      .definirFrequencia(1),
                ),
                const SizedBox(height: 12),
                _OpcaoFrequencia(
                  titulo: 'Toda semana',
                  descricao: 'Um aviso toda semana, às 10 horas.',
                  valor: 2,
                  escolhido: lembretes.frequencia == 2,
                  onPressed: () => context
                      .read<LembreteProvider>()
                      .definirFrequencia(2),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OpcaoFrequencia extends StatelessWidget {
  const _OpcaoFrequencia({
    required this.titulo,
    required this.descricao,
    required this.valor,
    required this.escolhido,
    required this.onPressed,
  });

  final String titulo;
  final String descricao;
  final int valor;
  final bool escolhido;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corBorda = escolhido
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
          side: BorderSide(color: corBorda, width: escolhido ? 3 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titulo),
            const SizedBox(height: 4),
            Text(descricao),
            if (escolhido) ...[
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
}
