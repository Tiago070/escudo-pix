class CenarioSinal {
  const CenarioSinal({required this.cenarioId, required this.sinalId});

  final int cenarioId;
  final int sinalId;

  factory CenarioSinal.fromMap(Map<String, Object?> mapa) => CenarioSinal(
    cenarioId: mapa['cenario_id'] as int,
    sinalId: mapa['sinal_id'] as int,
  );

  Map<String, Object?> toMap() => {
    'cenario_id': cenarioId,
    'sinal_id': sinalId,
  };
}
