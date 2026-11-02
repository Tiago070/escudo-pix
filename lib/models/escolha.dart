class Escolha {
  const Escolha({this.id, required this.tentativaId, required this.opcaoId});

  final int? id;
  final int tentativaId;
  final int opcaoId;

  factory Escolha.fromMap(Map<String, Object?> mapa) => Escolha(
    id: mapa['id'] as int?,
    tentativaId: mapa['tentativa_id'] as int,
    opcaoId: mapa['opcao_id'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'tentativa_id': tentativaId,
    'opcao_id': opcaoId,
  };
}
