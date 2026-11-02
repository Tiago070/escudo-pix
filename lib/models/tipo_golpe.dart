class TipoGolpe {
  const TipoGolpe({
    this.id,
    required this.codigo,
    required this.nome,
    required this.tema,
    required this.descricao,
    required this.orientacoes,
  });

  final int? id;
  final String codigo;
  final String nome;
  final String tema;
  final String descricao;
  final String orientacoes;

  factory TipoGolpe.fromMap(Map<String, Object?> mapa) => TipoGolpe(
    id: mapa['id'] as int?,
    codigo: mapa['codigo'] as String,
    nome: mapa['nome'] as String,
    tema: mapa['tema'] as String,
    descricao: mapa['descricao'] as String,
    orientacoes: mapa['orientacoes'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'codigo': codigo,
    'nome': nome,
    'tema': tema,
    'descricao': descricao,
    'orientacoes': orientacoes,
  };
}
