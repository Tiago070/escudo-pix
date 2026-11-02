import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/core/resultado_cenario.dart';

void main() {
  const casos = [
    (4, 2, false, ResultadoCenario.adequado),
    (3, 2, false, ResultadoCenario.parcial),
    (2, 2, false, ResultadoCenario.parcial),
    (1, 2, false, ResultadoCenario.inadequado),
    (0, 2, false, ResultadoCenario.inadequado),
    (8, 5, false, ResultadoCenario.adequado),
    (7, 5, false, ResultadoCenario.parcial),
    (5, 5, false, ResultadoCenario.parcial),
    (4, 5, false, ResultadoCenario.inadequado),
    (4, 3, true, ResultadoCenario.inadequado),
    (6, 3, true, ResultadoCenario.inadequado),
  ];

  for (final (pontos, etapas, critica, esperado) in casos) {
    test('calcula $esperado para $pontos pontos em $etapas etapas '
        '(escolha crítica: $critica)', () {
      expect(
        calcularResultado(
          pontosObtidos: pontos,
          etapas: etapas,
          houveEscolhaCritica: critica,
        ),
        esperado,
      );
    });
  }

  test('rejeita zero etapas', () {
    expect(
      () => calcularResultado(
        pontosObtidos: 0,
        etapas: 0,
        houveEscolhaCritica: false,
      ),
      throwsArgumentError,
    );
  });
}
