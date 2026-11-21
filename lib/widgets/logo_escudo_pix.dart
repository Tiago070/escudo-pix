import 'package:material_ui/material_ui.dart';

class LogoEscudoPix extends StatelessWidget {
  const LogoEscudoPix({super.key, required this.altura});

  final double altura;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logotipo do Escudo Pix',
      image: true,
      child: Image.asset(
        'assets/logo/escudo_pix_logo.png',
        height: altura,
        fit: BoxFit.contain,
      ),
    );
  }
}
