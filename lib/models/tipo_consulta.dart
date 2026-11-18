class TipoConsulta {
  const TipoConsulta({
    required this.tipo,
    required this.nome,
    required this.tema,
    required this.descricao,
    required this.orientacoes,
    required this.sinaisAlerta,
  });

  final int tipo;
  final String nome;
  final String tema;
  final String descricao;
  final String orientacoes;
  final List<String> sinaisAlerta;
}
