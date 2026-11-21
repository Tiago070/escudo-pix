import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class Banco {
  static const String nomeArquivo = 'escudo_pix.db';
  static const int versao = 2;

  static Future<Database> abrir() async {
    final caminho = p.join(await getDatabasesPath(), nomeArquivo);
    return openDatabase(
      caminho,
      version: versao,
      onConfigure: configurar,
      onCreate: criarTabelas,
      onUpgrade: atualizarTabelas,
    );
  }

  static Future<void> configurar(Database banco) async {
    await banco.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> atualizarTabelas(
    Database banco,
    int versaoAntiga,
    int versaoNova,
  ) async {
    if (versaoAntiga < 2) {
      // Como o app ainda nao tem usuarios reais, recria o banco para a versao 2 e a carga inicial repopula na abertura.
      await banco.execute('PRAGMA foreign_keys = OFF');
      for (final tabela in [
        'escolha',
        'tentativa',
        'cenario_sinal',
        'opcao',
        'mensagem',
        'cenario',
        'sinal_alerta',
        'tipo_golpe',
        'usuario',
      ]) {
        await banco.execute('DROP TABLE IF EXISTS $tabela');
      }
      await banco.execute('PRAGMA foreign_keys = ON');
      await criarTabelas(banco, versaoNova);
    }
  }

  static Future<void> criarTabelas(Database banco, int versao) async {
    await banco.execute('''
      CREATE TABLE usuario (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        tamanho_fonte INTEGER NOT NULL DEFAULT 0
          CHECK (tamanho_fonte BETWEEN 0 AND 4),
        tema INTEGER NOT NULL DEFAULT 0
          CHECK (tema BETWEEN 0 AND 2),
        lembretes INTEGER NOT NULL DEFAULT 0
          CHECK (lembretes BETWEEN 0 AND 2),
        faixa_etaria INTEGER
          CHECK (faixa_etaria IS NULL OR faixa_etaria BETWEEN 0 AND 3),
        motivo INTEGER
          CHECK (motivo IS NULL OR motivo BETWEEN 0 AND 4)
      )
    ''');
    await banco.execute('''
      CREATE TABLE tipo_golpe (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT NOT NULL UNIQUE,
        nome TEXT NOT NULL,
        tema TEXT NOT NULL,
        descricao TEXT NOT NULL,
        orientacoes TEXT NOT NULL
      )
    ''');
    await banco.execute('''
      CREATE TABLE cenario (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT NOT NULL UNIQUE,
        tipo_golpe_id INTEGER NOT NULL REFERENCES tipo_golpe(id),
        titulo TEXT NOT NULL,
        eh_legitimo INTEGER NOT NULL CHECK (eh_legitimo IN (0, 1)),
        dificuldade INTEGER NOT NULL DEFAULT 1,
        explicacao_final TEXT NOT NULL
      )
    ''');
    await banco.execute('''
      CREATE TABLE mensagem (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cenario_id INTEGER NOT NULL
          REFERENCES cenario(id) ON DELETE CASCADE,
        ordem INTEGER NOT NULL,
        remetente TEXT NOT NULL,
        texto TEXT NOT NULL,
        UNIQUE (cenario_id, ordem)
      )
    ''');
    await banco.execute('''
      CREATE TABLE opcao (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mensagem_id INTEGER NOT NULL
          REFERENCES mensagem(id) ON DELETE CASCADE,
        texto TEXT NOT NULL,
        pontos INTEGER NOT NULL CHECK (pontos BETWEEN 0 AND 2),
        critica INTEGER NOT NULL DEFAULT 0 CHECK (critica IN (0, 1)),
        consequencia TEXT NOT NULL,
        explicacao TEXT NOT NULL
      )
    ''');
    await banco.execute('''
      CREATE TABLE sinal_alerta (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT NOT NULL UNIQUE,
        descricao TEXT NOT NULL
      )
    ''');
    await banco.execute('''
      CREATE TABLE cenario_sinal (
        cenario_id INTEGER NOT NULL
          REFERENCES cenario(id) ON DELETE CASCADE,
        sinal_id INTEGER NOT NULL REFERENCES sinal_alerta(id),
        PRIMARY KEY (cenario_id, sinal_id)
      )
    ''');
    await banco.execute('''
      CREATE TABLE tentativa (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER NOT NULL REFERENCES usuario(id),
        cenario_id INTEGER NOT NULL REFERENCES cenario(id),
        data TEXT NOT NULL,
        concluida INTEGER NOT NULL DEFAULT 0,
        pontos_obtidos INTEGER NOT NULL DEFAULT 0,
        pontos_maximos INTEGER NOT NULL DEFAULT 0,
        resultado INTEGER
          CHECK (resultado IS NULL OR resultado BETWEEN 0 AND 2)
      )
    ''');
    await banco.execute('''
      CREATE TABLE escolha (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tentativa_id INTEGER NOT NULL
          REFERENCES tentativa(id) ON DELETE CASCADE,
        opcao_id INTEGER NOT NULL REFERENCES opcao(id)
      )
    ''');
  }
}
