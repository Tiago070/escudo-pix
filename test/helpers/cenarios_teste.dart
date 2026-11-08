import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import 'package:escudo_pix/data/carga_inicial.dart';

class CenariosTesteBundle extends CachingAssetBundle {
  CenariosTesteBundle({this.conteudo});

  final String? conteudo;

  @override
  Future<ByteData> load(String key) {
    if (key != 'assets/cenarios.json') {
      throw ArgumentError.value(key, 'key', 'Asset de teste não encontrado.');
    }

    final bytes = conteudo == null
        ? File('test/fixtures/cenarios_teste.json').readAsBytesSync()
        : utf8.encode(conteudo!);
    return Future.value(ByteData.sublistView(Uint8List.fromList(bytes)));
  }
}

Future<void> carregarCenariosDeTeste(Database banco, {AssetBundle? pacote}) {
  return CargaInicial(
    banco,
    pacote: pacote ?? CenariosTesteBundle(),
  ).carregar();
}
