import 'package:flutter_test/flutter_test.dart';

import 'package:escudo_pix/data/usuario_repository.dart';
import 'package:escudo_pix/models/usuario.dart';
import 'package:escudo_pix/providers/fonte_provider.dart';

import 'helpers/banco_teste.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('salva no usuário o índice da escala escolhida', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final repositorio = UsuarioRepository(banco);
    final id = await repositorio.criar('Pessoa');
    final provedor = FonteProvider(repositorio);
    provedor.sincronizar(await repositorio.obter(id: id));

    expect(await provedor.definirEscala(EscalaFonte.grande), isTrue);

    expect((await repositorio.obter(id: id))!.tamanhoFonte, 1);
    expect(provedor.escala, EscalaFonte.grande);
  });

  test(
    'sincroniza a escala do perfil e ignora o mesmo id em seguida',
    () async {
      final banco = await abrirBancoDeTeste();
      addTearDown(banco.close);
      final id = await banco.insert('usuario', {
        'nome': 'Pessoa',
        'tamanho_fonte': 2,
      });
      final repositorio = UsuarioRepository(banco);
      final usuario = await repositorio.obter(id: id);
      final provedor = FonteProvider(repositorio);

      provedor.sincronizar(usuario);
      expect(provedor.escala, EscalaFonte.muitoGrande);

      await provedor.definirEscala(EscalaFonte.grande);
      provedor.sincronizar(usuario);

      expect(provedor.escala, EscalaFonte.grande);
      expect((await repositorio.obter(id: id))!.tamanhoFonte, 1);
    },
  );

  test('id de usuário diferente sincroniza e limita índice inválido', () async {
    final banco = await abrirBancoDeTeste();
    addTearDown(banco.close);
    final provedor = FonteProvider(UsuarioRepository(banco));

    provedor.sincronizar(
      const Usuario(id: 1, nome: 'Pessoa', tamanhoFonte: 99),
    );

    expect(provedor.escala, EscalaFonte.muitoGrande);
  });

  test('falha ao salvar restaura a escala anterior', () async {
    final banco = await abrirBancoDeTeste();
    final repositorio = UsuarioRepository(banco);
    final id = await repositorio.criar('Pessoa');
    final provedor = FonteProvider(repositorio);
    provedor.sincronizar(await repositorio.obter(id: id));
    await banco.close();

    expect(await provedor.definirEscala(EscalaFonte.grande), isFalse);
    expect(provedor.escala, EscalaFonte.normal);
  });
}
