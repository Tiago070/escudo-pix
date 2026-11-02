class Tentativa {
  const Tentativa({
    this.id,
    required this.usuarioId,
    required this.cenarioId,
    required this.data,
    this.concluida = false,
    this.pontosObtidos = 0,
    this.pontosMaximos = 0,
    this.resultado,
  });

  final int? id;
  final int usuarioId;
  final int cenarioId;
  final String data;
  final bool concluida;
  final int pontosObtidos;
  final int pontosMaximos;
  final int? resultado;

  factory Tentativa.fromMap(Map<String, Object?> mapa) => Tentativa(
    id: mapa['id'] as int?,
    usuarioId: mapa['usuario_id'] as int,
    cenarioId: mapa['cenario_id'] as int,
    data: mapa['data'] as String,
    concluida: mapa['concluida'] == 1,
    pontosObtidos: mapa['pontos_obtidos'] as int,
    pontosMaximos: mapa['pontos_maximos'] as int,
    resultado: mapa['resultado'] as int?,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'usuario_id': usuarioId,
    'cenario_id': cenarioId,
    'data': data,
    'concluida': concluida ? 1 : 0,
    'pontos_obtidos': pontosObtidos,
    'pontos_maximos': pontosMaximos,
    'resultado': resultado,
  };
}
