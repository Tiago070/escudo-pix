class CenarioResumo {
  const CenarioResumo({
    required this.id,
    required this.titulo,
    this.concluido = false,
  });

  final int id;
  final String titulo;
  final bool concluido;
}
