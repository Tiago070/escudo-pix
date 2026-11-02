import 'package:flutter/foundation.dart';

enum EscalaFonte {
  normal(1.0),
  grande(1.25),
  muitoGrande(1.5);

  const EscalaFonte(this.multiplicador);

  final double multiplicador;
}

class FonteProvider extends ChangeNotifier {
  EscalaFonte _escala = EscalaFonte.normal;

  EscalaFonte get escala => _escala;
  double get multiplicador => _escala.multiplicador;

  void definirEscala(EscalaFonte escala) {
    if (_escala == escala) {
      return;
    }

    _escala = escala;
    notifyListeners();
  }
}
