import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'core/app_theme.dart';
import 'data/banco.dart';
import 'data/carga_inicial.dart';
import 'data/cenario_repository.dart';
import 'data/tentativa_repository.dart';
import 'data/usuario_repository.dart';
import 'providers/aparencia_provider.dart';
import 'providers/fonte_provider.dart';
import 'providers/treino_provider.dart';
import 'providers/usuario_provider.dart';
import 'screens/ajuda_screen.dart';
import 'screens/cenarios_screen.dart';
import 'screens/erro_inicializacao_screen.dart';
import 'screens/historico_screen.dart';
import 'screens/perfil_screen.dart';
import 'widgets/logo_escudo_pix.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final banco = await Banco.abrir();
    await CargaInicial(banco).carregar();
    runApp(MyApp(banco: banco));
  } catch (erro, stackTrace) {
    debugPrint('Falha ao inicializar o aplicativo: $erro\n$stackTrace');
    runApp(const ErroInicializacaoScreen());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.banco, this.random});

  final Database banco;
  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Database>.value(value: banco),
        ChangeNotifierProvider(
          create: (context) =>
              UsuarioProvider(UsuarioRepository(context.read<Database>()))
                ..carregar(),
        ),
        ChangeNotifierProxyProvider<UsuarioProvider, FonteProvider>(
          create: (context) =>
              FonteProvider(UsuarioRepository(context.read<Database>())),
          update: (_, usuarioProvider, fonteProvider) =>
              fonteProvider!..sincronizar(usuarioProvider.usuario),
        ),
        ChangeNotifierProxyProvider<UsuarioProvider, AparenciaProvider>(
          create: (context) =>
              AparenciaProvider(UsuarioRepository(context.read<Database>())),
          update: (_, usuarioProvider, aparenciaProvider) =>
              aparenciaProvider!..sincronizar(usuarioProvider.usuario),
        ),
        ChangeNotifierProvider(
          create: (context) => TreinoProvider(
            CenarioRepository(context.read<Database>()),
            TentativaRepository(context.read<Database>()),
            random: random,
          ),
        ),
      ],
      child: Consumer2<FonteProvider, AparenciaProvider>(
        builder: (context, fonte, aparencia, _) => MaterialApp(
          title: 'Escudo Pix',
          theme: aparencia.themeData,
          builder: (context, child) {
            final escalaSistema =
                MediaQuery.textScalerOf(context).scale(18) / 18;
            final fator = max(fonte.multiplicador, escalaSistema).toDouble();
            // Respeita a configuração do celular e nunca fica abaixo de 18 sp.
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(fator)),
              child: child!,
            );
          },
          home: const RoteadorInicial(),
        ),
      ),
    );
  }
}

class RoteadorInicial extends StatelessWidget {
  const RoteadorInicial({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UsuarioProvider>(
      builder: (context, provedor, _) {
        if (!provedor.carregado) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando perfil',
              ),
            ),
          );
        }

        return provedor.usuario == null
            ? const PerfilScreen(editar: false)
            : const InicioScreen();
      },
    );
  }
}

class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  String _saudacaoPorMotivo(int? motivo) {
    return switch (motivo) {
      0 => 'Treine um pouco a cada dia para reconhecer sinais de golpe.',
      1 => 'Aqui você pratica com segurança. Nada do que aparece é real.',
      2 => 'Experimente os cenários antes de ensinar outras pessoas.',
      _ => 'Escolha um cenário e treine no seu ritmo.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<UsuarioProvider>().usuario;
    final nome = usuario?.nome ?? 'Visitante';
    final saudacao = _saudacaoPorMotivo(usuario?.motivo);
    final cores = Theme.of(context).extension<AppThemeColors>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const PerfilScreen(editar: true),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.person),
                  label: const Text('Perfil'),
                ),
              ),
              const SizedBox(height: 12),
              const Center(child: LogoEscudoPix(altura: 120)),
              const SizedBox(height: 16),
              Text(
                'Escudo Pix',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Olá, $nome.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                saudacao,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: cores?.secundario),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const CenariosScreen(),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 72),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
                icon: const Icon(Icons.shield),
                label: const Text(
                  'Treinar',
                  style: TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 160,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const HistoricoScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: const Text('Histórico'),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const AjudaScreen(),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: const Text('Ajuda'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
