String formatarData(String dataIso) {
  final data = DateTime.parse(dataIso).toLocal();

  String doisDigitos(int valor) => valor.toString().padLeft(2, '0');

  return '${doisDigitos(data.day)}/${doisDigitos(data.month)}/${data.year} '
      'às ${doisDigitos(data.hour)}:${doisDigitos(data.minute)}';
}
