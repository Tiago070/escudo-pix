class SinalAlerta {
  const SinalAlerta({this.id, required this.codigo, required this.descricao});

  final int? id;
  final String codigo;
  final String descricao;

  factory SinalAlerta.fromMap(Map<String, Object?> mapa) => SinalAlerta(
    id: mapa['id'] as int?,
    codigo: mapa['codigo'] as String,
    descricao: mapa['descricao'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'codigo': codigo,
    'descricao': descricao,
  };
}
