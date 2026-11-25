import 'package:material_ui/material_ui.dart';

import 'ajuda_screen.dart';
import 'cenarios_screen.dart';
import 'historico_screen.dart';

class NavegacaoScreen extends StatefulWidget {
  const NavegacaoScreen({super.key, this.indiceInicial = 0});

  final int indiceInicial;

  @override
  State<NavegacaoScreen> createState() => _NavegacaoScreenState();
}

class _NavegacaoScreenState extends State<NavegacaoScreen> {
  late int _indiceAtual;
  int _versaoHistorico = 0;

  List<Widget> get _telas => [
    const CenariosScreen(),
    HistoricoScreen(key: ValueKey(_versaoHistorico)),
    const AjudaScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _indiceAtual = widget.indiceInicial.clamp(0, _telas.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indiceAtual,
        children: _telas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (indice) {
          setState(() {
            if (indice == 1) {
              _versaoHistorico++;
            }
            _indiceAtual = indice;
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
