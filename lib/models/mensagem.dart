class Mensagem {
  const Mensagem({
    this.id,
    required this.cenarioId,
    required this.ordem,
    required this.remetente,
    required this.texto,
  });

  final int? id;
  final int cenarioId;
  final int ordem;
  final String remetente;
  final String texto;

  factory Mensagem.fromMap(Map<String, Object?> mapa) => Mensagem(
    id: mapa['id'] as int?,
    cenarioId: mapa['cenario_id'] as int,
    ordem: mapa['ordem'] as int,
    remetente: mapa['remetente'] as String,
    texto: mapa['texto'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'cenario_id': cenarioId,
    'ordem': ordem,
    'remetente': remetente,
    'texto': texto,
  };
}
