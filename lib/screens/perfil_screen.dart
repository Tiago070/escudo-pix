import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/fonte_provider.dart';
import '../providers/usuario_provider.dart';
import '../widgets/botao_principal.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key, this.editar = false});

  final bool editar;

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final TextEditingController _nomeController;
  bool _salvando = false;
  int? _faixaEtaria;
  int? _motivo;

  @override
  void initState() {
    super.initState();
    final usuario = context.read<UsuarioProvider>().usuario;
    _nomeController = TextEditingController(
      text: widget.editar ? (usuario?.nome ?? '') : '',
    );
    if (widget.editar) {
      _faixaEtaria = usuario?.faixaEtaria;
      _motivo = usuario?.motivo;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    setState(() {
      _salvando = true;
    });

    try {
      final usuarioProvider = context.read<UsuarioProvider>();
      if (widget.editar) {
        await usuarioProvider.atualizarPerfil(
          _nomeController.text,
          _faixaEtaria,
          _motivo,
        );
        if (!mounted) {
          return;
        }
        context.read<FonteProvider>().sincronizar(usuarioProvider.usuario);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil atualizado.')),
        );
        Navigator.of(context).pop();
      } else {
        await usuarioProvider.criar(
          _nomeController.text,
          faixaEtaria: _faixaEtaria,
          motivo: _motivo,
        );
        if (!mounted) {
          return;
        }
        context.read<FonteProvider>().sincronizar(usuarioProvider.usuario);
      }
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
    final cores = Theme.of(context).extension<AppThemeColors>();
    return Scaffold(
      appBar: widget.editar
          ? AppBar(title: const Text('Perfil'))
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  mainAxisAlignment: widget.editar
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!widget.editar) ...[
                      Text(
                        'Bem-vindo ao Escudo Pix',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Aqui você treina, sem risco, como reconhecer mensagens '
                        'de golpe. Nada do que aparece é real.',
                      ),
                      const SizedBox(height: 32),
                    ],
                    TextField(
                      controller: _nomeController,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontSize: 20),
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Seu nome ou apelido',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Qual é a sua faixa de idade?',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    for (final opcao in const [
                      (valor: 0, rotulo: 'Menos de 60 anos'),
                      (valor: 1, rotulo: '60 a 69 anos'),
                      (valor: 2, rotulo: '70 a 79 anos'),
                      (valor: 3, rotulo: '80 anos ou mais'),
                      (valor: null, rotulo: 'Prefiro não informar'),
                    ]) ...[
                      _BotaoOpcaoPerfil(
                        rotulo: opcao.rotulo,
                        escolhida: _faixaEtaria == opcao.valor,
                        onPressed: () {
                          setState(() {
                            _faixaEtaria = opcao.valor;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      'Por que você quer usar o app?',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    for (final opcao in const [
                      (valor: 0, rotulo: 'Quero me prevenir de golpes'),
                      (
                        valor: 1,
                        rotulo: 'Já fui vítima de golpe e quero me proteger',
                      ),
                      (valor: 2, rotulo: 'Quero ensinar outra pessoa'),
                      (valor: 3, rotulo: 'Um familiar ou amigo me indicou'),
                      (valor: 4, rotulo: 'Outro motivo'),
                      (valor: null, rotulo: 'Prefiro não informar'),
                    ]) ...[
                      _BotaoOpcaoPerfil(
                        rotulo: opcao.rotulo,
                        escolhida: _motivo == opcao.valor,
                        onPressed: () {
                          setState(() {
                            _motivo = opcao.valor;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Estas respostas são opcionais e ficam só neste celular. '
                      'Não pedimos senha.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: cores?.secundario,
                      ),
                    ),
                    const SizedBox(height: 32),
                    BotaoPrincipal(
                      texto: widget.editar ? 'Salvar' : 'Começar',
                      onPressed: _salvando ? null : _salvar,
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

class _BotaoOpcaoPerfil extends StatelessWidget {
  const _BotaoOpcaoPerfil({
    required this.rotulo,
    required this.escolhida,
    required this.onPressed,
  });

  final String rotulo;
  final bool escolhida;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final corBorda = escolhida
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
          side: BorderSide(color: corBorda, width: escolhida ? 3 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(rotulo),
            if (escolhida) ...[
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

