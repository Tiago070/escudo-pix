class TentativaHistorico {
  const TentativaHistorico({
    required this.id,
    required this.tituloCenario,
    required this.nomeTipoGolpe,
    required this.tema,
    required this.data,
    required this.pontosObtidos,
    required this.pontosMaximos,
    required this.resultado,
  });

  final int id;
  final String tituloCenario;
  final String nomeTipoGolpe;
  final String tema;
  final String data;
  final int pontosObtidos;
  final int pontosMaximos;
  final int resultado;
}
