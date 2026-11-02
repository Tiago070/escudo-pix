import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:escudo_pix/data/banco.dart';

Future<Database> abrirBancoDeTeste() {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: Banco.versao,
      onConfigure: Banco.configurar,
      onCreate: Banco.criarTabelas,
    ),
  );
}
