import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/core/app_theme.dart';
import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/providers/aparencia_provider.dart';

import 'helpers/banco_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('salva no usuário o tema escolhido', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final repositorio = UsuarioRepository(banco);
    final id = await repositorio.criar('Pessoa');
    final provedor = AparenciaProvider(repositorio);
    provedor.sincronizar(await repositorio.obter(id: id));

    expect(
      await provedor.definirTema(TemaAparencia.escuro),
      isTrue,
    );

    expect((await repositorio.obter(id: id))!.tema, 1);
    expect(provedor.tema, TemaAparencia.escuro);
  });

  test('sincroniza o tema do perfil e ignora o mesmo id em seguida', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final id = await banco.insert('usuario', {
      'nome': 'Pessoa',
      'tema': 2,
    });
    final repositorio = UsuarioRepository(banco);
    final usuario = await repositorio.obter(id: id);
    final provedor = AparenciaProvider(repositorio);

    provedor.sincronizar(usuario);
    expect(provedor.tema, TemaAparencia.altoContraste);

    await provedor.definirTema(TemaAparencia.claro);
    provedor.sincronizar(usuario);

    expect(provedor.tema, TemaAparencia.claro);
    expect((await repositorio.obter(id: id))!.tema, 0);
  });

  test('falha ao salvar restaura o tema anterior', () async {
    final banco = await abrirBancoDeTeste();
    final repositorio = UsuarioRepository(banco);
    final id = await repositorio.criar('Pessoa');
    final provedor = AparenciaProvider(repositorio);
    provedor.sincronizar(await repositorio.obter(id: id));
    await banco.close();

    expect(await provedor.definirTema(TemaAparencia.escuro), isFalse);
    expect(provedor.tema, TemaAparencia.claro);
  });
}
