import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/banco.dart';
import 'data/carga_inicial.dart';
import 'providers/fonte_provider.dart';
import 'screens/cenarios_screen.dart';
import 'screens/erro_inicializacao_screen.dart';
import 'screens/historico_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final banco = await Banco.abrir();
    await CargaInicial(banco).carregar();
    runApp(const MyApp());
  } catch (erro, stackTrace) {
    debugPrint('Falha ao inicializar o aplicativo: $erro\n$stackTrace');
    runApp(const ErroInicializacaoScreen());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FonteProvider())],
      child: MaterialApp(
        title: 'Escudo Pix',
        theme: AppTheme.light,
        home: const InicioScreen(),
      ),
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

  static const List<Widget> _telas = [CenariosScreen(), HistoricoScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_abaSelecionada],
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
        ],
      ),
    );
  }
}
