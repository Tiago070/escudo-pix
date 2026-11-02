class DesempenhoTipo {
  const DesempenhoTipo({
    required this.tipoGolpeId,
    required this.nome,
    required this.tema,
    required this.pontosObtidos,
    required this.pontosMaximos,
  });

  final int tipoGolpeId;
  final String nome;
  final String tema;
  final int pontosObtidos;
  final int pontosMaximos;

  double get proporcao =>
      pontosMaximos == 0 ? 0 : pontosObtidos / pontosMaximos;
}
