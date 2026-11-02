enum ResultadoCenario {
  inadequado(0),
  parcial(1),
  adequado(2);

  const ResultadoCenario(this.valor);

  final int valor;
}

ResultadoCenario calcularResultado({
  required int pontosObtidos,
  required int etapas,
  required bool houveEscolhaCritica,
}) {
  if (etapas <= 0) {
    throw ArgumentError.value(etapas, 'etapas');
  }

  final pontosPossiveis = etapas * 2;
  if (houveEscolhaCritica || pontosObtidos * 2 < pontosPossiveis) {
    return ResultadoCenario.inadequado;
  }
  if (pontosObtidos * 5 >= pontosPossiveis * 4) {
    return ResultadoCenario.adequado;
  }
  return ResultadoCenario.parcial;
}
