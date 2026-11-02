class Opcao {
  const Opcao({
    this.id,
    required this.mensagemId,
    required this.texto,
    required this.pontos,
    this.critica = false,
    required this.consequencia,
    required this.explicacao,
  });

  final int? id;
  final int mensagemId;
  final String texto;
  final int pontos;
  final bool critica;
  final String consequencia;
  final String explicacao;

  factory Opcao.fromMap(Map<String, Object?> mapa) => Opcao(
    id: mapa['id'] as int?,
    mensagemId: mapa['mensagem_id'] as int,
    texto: mapa['texto'] as String,
    pontos: mapa['pontos'] as int,
    critica: mapa['critica'] == 1,
    consequencia: mapa['consequencia'] as String,
    explicacao: mapa['explicacao'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'mensagem_id': mensagemId,
    'texto': texto,
    'pontos': pontos,
    'critica': critica ? 1 : 0,
    'consequencia': consequencia,
    'explicacao': explicacao,
  };
}
