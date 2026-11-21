class Usuario {
  const Usuario({
    this.id,
    required this.nome,
    this.tamanhoFonte = 0,
    this.tema = 0,
    this.lembretes = 0,
    this.faixaEtaria,
    this.motivo,
  });

  final int? id;
  final String nome;
  final int tamanhoFonte;
  final int tema;
  final int lembretes;
  final int? faixaEtaria;
  final int? motivo;

  factory Usuario.fromMap(Map<String, Object?> mapa) => Usuario(
    id: mapa['id'] as int?,
    nome: mapa['nome'] as String,
    tamanhoFonte: mapa['tamanho_fonte'] as int,
    tema: mapa['tema'] as int? ?? 0,
    lembretes: mapa['lembretes'] as int? ?? 0,
    faixaEtaria: mapa['faixa_etaria'] as int?,
    motivo: mapa['motivo'] as int?,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'tamanho_fonte': tamanhoFonte,
    'tema': tema,
    'lembretes': lembretes,
    'faixa_etaria': faixaEtaria,
    'motivo': motivo,
  };
}
