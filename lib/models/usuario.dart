class Usuario {
  const Usuario({this.id, required this.nome, this.tamanhoFonte = 0});

  final int? id;
  final String nome;
  final int tamanhoFonte;

  factory Usuario.fromMap(Map<String, Object?> mapa) => Usuario(
    id: mapa['id'] as int?,
    nome: mapa['nome'] as String,
    tamanhoFonte: mapa['tamanho_fonte'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'tamanho_fonte': tamanhoFonte,
  };
}
