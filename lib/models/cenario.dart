class Cenario {
  const Cenario({
    this.id,
    required this.codigo,
    required this.tipoGolpeId,
    required this.titulo,
    required this.ehLegitimo,
    this.dificuldade = 1,
    required this.explicacaoFinal,
  });

  final int? id;
  final String codigo;
  final int tipoGolpeId;
  final String titulo;
  final bool ehLegitimo;
  final int dificuldade;
  final String explicacaoFinal;

  factory Cenario.fromMap(Map<String, Object?> mapa) => Cenario(
    id: mapa['id'] as int?,
    codigo: mapa['codigo'] as String,
    tipoGolpeId: mapa['tipo_golpe_id'] as int,
    titulo: mapa['titulo'] as String,
    ehLegitimo: mapa['eh_legitimo'] == 1,
    dificuldade: mapa['dificuldade'] as int,
    explicacaoFinal: mapa['explicacao_final'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'codigo': codigo,
    'tipo_golpe_id': tipoGolpeId,
    'titulo': titulo,
    'eh_legitimo': ehLegitimo ? 1 : 0,
    'dificuldade': dificuldade,
    'explicacao_final': explicacaoFinal,
  };
}
