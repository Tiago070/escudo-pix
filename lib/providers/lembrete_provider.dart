import 'package:flutter/foundation.dart';

import '../data/cenario_repository.dart';
import '../data/tentativa_repository.dart';
import '../data/usuario_repository.dart';
import '../models/usuario.dart';
import '../services/lembrete_service.dart';
import 'treino_provider.dart';

class LembreteProvider extends ChangeNotifier {
  LembreteProvider(
    this._servico,
    this._usuarioRepository,
    this._tentativaRepository,
    this._cenarioRepository,
  );

  static const String mensagemPermissaoNegada =
      'Para receber lembretes, permita as notificações nas configurações do celular.';

  final LembreteService _servico;
  final UsuarioRepository _usuarioRepository;
  final TentativaRepository _tentativaRepository;
  final CenarioRepository _cenarioRepository;

  Usuario? _usuario;
  String? _mensagemPermissao;
  bool _emPrimeiroPlano = true;
  FaseTreino _faseTreinoAnterior = FaseTreino.inativo;

  int get frequencia => _usuario?.lembretes ?? 0;
  bool get ativo => frequencia > 0;
  String? get mensagemPermissao => _mensagemPermissao;

  void sincronizar(Usuario? usuario) {
    if (usuario?.id == _usuario?.id) {
      if (usuario != null &&
          _usuario != null &&
          usuario.lembretes != _usuario!.lembretes) {
        _usuario = usuario;
        notifyListeners();
      } else {
        _usuario = usuario ?? _usuario;
      }
      return;
    }
    _usuario = usuario;
    _mensagemPermissao = null;
    notifyListeners();
  }

  void sincronizarTreino(TreinoProvider treino) {
    final fase = treino.fase;
    final concluiuAgora = fase == FaseTreino.resumo &&
        _faseTreinoAnterior != FaseTreino.resumo;
    final estavaEmTentativa =
        _faseTreinoAnterior == FaseTreino.conversa ||
            _faseTreinoAnterior == FaseTreino.feedback ||
            _faseTreinoAnterior == FaseTreino.erro;
    final abandonouAgora =
        estavaEmTentativa && fase == FaseTreino.inativo;

    _faseTreinoAnterior = fase;

    if (concluiuAgora || abandonouAgora) {
      _agendarAssincrono();
    }
  }

  void _agendarAssincrono() {
    // Dispara sem aguardar para não bloquear o fluxo de UI/provider.
    aoConcluirOuAbandonarTreino();
  }

  Future<bool> definirFrequencia(int valor) async {
    if (valor < 0 || valor > 2) {
      throw ArgumentError.value(valor, 'valor', 'Frequência inválida.');
    }
    final usuario = _usuario;
    if (usuario == null || usuario.id == null) {
      return false;
    }

    if (valor == 0) {
      await _usuarioRepository.atualizarLembretes(usuario.id!, 0);
      _usuario = Usuario(
        id: usuario.id,
        nome: usuario.nome,
        tamanhoFonte: usuario.tamanhoFonte,
        tema: usuario.tema,
        lembretes: 0,
        faixaEtaria: usuario.faixaEtaria,
        motivo: usuario.motivo,
      );
      _mensagemPermissao = null;
      await _servico.cancelar();
      notifyListeners();
      return true;
    }

    if (!ativo) {
      final concedida = await _servico.solicitarPermissao();
      if (!concedida) {
        _mensagemPermissao = mensagemPermissaoNegada;
        notifyListeners();
        return false;
      }
    }

    await _usuarioRepository.atualizarLembretes(usuario.id!, valor);
    _usuario = Usuario(
      id: usuario.id,
      nome: usuario.nome,
      tamanhoFonte: usuario.tamanhoFonte,
      tema: usuario.tema,
      lembretes: valor,
      faixaEtaria: usuario.faixaEtaria,
      motivo: usuario.motivo,
    );
    _mensagemPermissao = null;
    notifyListeners();

    if (!_emPrimeiroPlano) {
      await _aplicarAgendamento();
    }
    return true;
  }

  Future<void> aoIrParaSegundoPlano() async {
    _emPrimeiroPlano = false;
    await _aplicarAgendamento();
  }

  Future<void> aoVoltarPrimeiroPlano() async {
    _emPrimeiroPlano = true;
    await _servico.cancelar();
  }

  Future<void> aoConcluirOuAbandonarTreino() async {
    await _aplicarAgendamento();
  }

  Future<void> _aplicarAgendamento() async {
    final usuario = _usuario;
    if (usuario == null || usuario.id == null || usuario.lembretes == 0) {
      await _servico.cancelar();
      return;
    }

    final usuarioId = usuario.id!;
    final frequencia = usuario.lembretes == 1
        ? Frequencia.diaria
        : Frequencia.semanal;

    try {
      final incompleta =
          await _tentativaRepository.possuiTentativaIncompleta(usuarioId);
      if (incompleta) {
        await _servico.agendar(
          frequencia,
          'Você deixou um treino pela metade. Vamos terminar?',
        );
        return;
      }

      final porTema = await _cenarioRepository.listarPorTema(
        usuarioId: usuarioId,
      );
      final cenarios = porTema.values.expand((lista) => lista).toList();
      final todosConcluidos =
          cenarios.isNotEmpty && cenarios.every((c) => c.concluido);
      if (todosConcluidos) {
        await _servico.cancelar();
        return;
      }

      await _servico.agendar(
        frequencia,
        'Ainda há cenários para treinar. Que tal fazer um agora?',
      );
    } catch (_) {
      // Mantém o estado atual em caso de falha ao consultar ou agendar.
    }
  }
}
