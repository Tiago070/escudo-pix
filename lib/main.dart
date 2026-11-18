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
import 'providers/fonte_provider.dart';
import 'providers/treino_provider.dart';
import 'providers/usuario_provider.dart';
import 'screens/cenarios_screen.dart';
import 'screens/erro_inicializacao_screen.dart';
import 'screens/ajuda_screen.dart';
import 'screens/historico_screen.dart';
import 'screens/perfil_screen.dart';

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
        ChangeNotifierProvider(
          create: (context) => TreinoProvider(
            CenarioRepository(context.read<Database>()),
            TentativaRepository(context.read<Database>()),
            random: random,
          ),
        ),
      ],
      child: Consumer<FonteProvider>(
        builder: (context, fonte, _) => MaterialApp(
          title: 'Escudo Pix',
          theme: AppTheme.light,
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
            ? const PerfilScreen()
            : const InicioScreen();
      },
    );
  }
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _abaSelecionada = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _abaSelecionada == 0
          ? const CenariosScreen()
          : _abaSelecionada == 1
          ? const HistoricoScreen()
          : const AjudaScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaSelecionada,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (indice) {
          setState(() {
            _abaSelecionada = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'Cenários',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Histórico',
          ),
          NavigationDestination(
            icon: Icon(Icons.help_outline),
            selectedIcon: Icon(Icons.help),
            label: 'Ajuda',
          ),
        ],
      ),
    );
  }
}
