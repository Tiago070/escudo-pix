import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/resultado_cenario.dart';
import '../data/cenario_repository.dart';
import '../data/tentativa_repository.dart';
import '../models/cenario_completo.dart';
import '../models/cenario_resumo.dart';
import '../models/mensagem.dart';
import '../models/opcao.dart';

enum FaseTreino { inativo, carregando, conversa, feedback, resumo, erro }

class TreinoProvider extends ChangeNotifier {
  TreinoProvider(
    this._cenarioRepository,
    this._tentativaRepository, {
    Random? random,
  }) : _random = random ?? Random();

  final CenarioRepository _cenarioRepository;
  final TentativaRepository _tentativaRepository;
  final Random _random;
  FaseTreino _fase = FaseTreino.inativo;
  CenarioCompleto? _cenario;
  List<Opcao> _opcoesExibidas = const [];
  final List<Opcao> _escolhidas = [];
  Opcao? _opcaoEscolhida;
  ResultadoCenario? _resultado;
  String? _mensagemErro;
  int? _tentativaId;
  int? _usuarioIdAtual;
  int? _cenarioIdAtual;
  int _indiceEtapa = 0;
  bool _operacaoEmAndamento = false;
  bool _descartado = false;
  Map<String, List<CenarioResumo>> _cenariosPorTema = const {};

  FaseTreino get fase => _fase;
  Map<String, List<CenarioResumo>> get cenariosPorTema => _cenariosPorTema;
  CenarioCompleto? get cenario => _cenario;
  Mensagem? get mensagemAtual {
    final mensagens = _cenario?.mensagens;
    if (mensagens == null ||
        _indiceEtapa < 0 ||
        _indiceEtapa >= mensagens.length) {
      return null;
    }
    return mensagens[_indiceEtapa].mensagem;
  }

  List<Opcao> get opcoesExibidas => _opcoesExibidas;
  Opcao? get opcaoEscolhida => _opcaoEscolhida;
  List<Opcao> get escolhidas => List.unmodifiable(_escolhidas);
  int get numeroEtapa => _cenario == null ? 0 : _indiceEtapa + 1;
  int get totalEtapas => _cenario?.mensagens.length ?? 0;
  ResultadoCenario? get resultado => _resultado;
  int get pontosObtidos =>
      _escolhidas.fold(0, (total, opcao) => total + opcao.pontos);
  int get pontosMaximos => 2 * totalEtapas;
  String? get mensagemErro => _mensagemErro;

  Future<void> carregarCenarios({required int usuarioId}) async {
    if (_descartado || _operacaoEmAndamento) {
      return;
    }

    _operacaoEmAndamento = true;
    _fase = FaseTreino.carregando;
    _mensagemErro = null;
    _notificar();

    try {
      final cenarios = await _cenarioRepository.listarPorTema(
        usuarioId: usuarioId,
      );
      if (_descartado) {
        return;
      }

      _cenariosPorTema = Map.unmodifiable({
        for (final entrada in cenarios.entries)
          entrada.key: List<CenarioResumo>.unmodifiable(entrada.value),
      });
      _fase = FaseTreino.inativo;
      _notificar();
    } catch (_) {
      if (!_descartado) {
        _definirErro('Não foi possível carregar os cenários.');
      }
    } finally {
      _operacaoEmAndamento = false;
    }
  }

  Future<void> iniciar({required int usuarioId, required int cenarioId}) async {
    if (_descartado || _operacaoEmAndamento) {
      return;
    }

    _operacaoEmAndamento = true;
    final tentativaAnterior = _tentativaId;
    final abandonarAnterior =
        (_fase == FaseTreino.conversa || _fase == FaseTreino.feedback) &&
        tentativaAnterior != null;
    _usuarioIdAtual = usuarioId;
    _cenarioIdAtual = cenarioId;
    _limparDadosTreino();
    _fase = FaseTreino.carregando;
    _notificar();

    try {
      if (abandonarAnterior) {
        await _tentativaRepository.abandonar(tentativaAnterior);
        if (_descartado) {
          return;
        }
      }

      final cenario = await _cenarioRepository.carregarCompleto(cenarioId);
      if (_descartado) {
        return;
      }
      if (cenario == null || cenario.mensagens.isEmpty) {
        _definirErro(
          cenario == null
              ? 'Cenário não encontrado.'
              : 'Este cenário não tem etapas para iniciar.',
        );
        return;
      }

      final tentativaId = await _tentativaRepository.iniciar(
        usuarioId: usuarioId,
        cenarioId: cenarioId,
      );
      if (_descartado) {
        return;
      }

      _cenario = cenario;
      _tentativaId = tentativaId;
      _indiceEtapa = 0;
      _embaralharOpcoesDaEtapa();
      _fase = FaseTreino.conversa;
      _mensagemErro = null;
      _notificar();
    } catch (_) {
      if (!_descartado) {
        _definirErro('Não foi possível iniciar o treino.');
      }
    } finally {
      _operacaoEmAndamento = false;
    }
  }

  Future<void> escolher(Opcao opcao) async {
    if (_descartado ||
        _operacaoEmAndamento ||
        _fase != FaseTreino.conversa ||
        _tentativaId == null) {
      return;
    }

    final indiceOpcao = _opcoesExibidas.indexWhere(
      (exibida) => exibida.id != null && exibida.id == opcao.id,
    );
    if (indiceOpcao < 0) {
      return;
    }

    _operacaoEmAndamento = true;
    final opcaoValida = _opcoesExibidas[indiceOpcao];
    try {
      await _tentativaRepository.registrarEscolha(
        tentativaId: _tentativaId!,
        opcaoId: opcaoValida.id!,
      );
      if (_descartado) {
        return;
      }
      _escolhidas.add(opcaoValida);
      _opcaoEscolhida = opcaoValida;
      _fase = FaseTreino.feedback;
      _notificar();
    } catch (_) {
      if (!_descartado) {
        _definirErro('Não foi possível registrar a escolha.');
      }
    } finally {
      _operacaoEmAndamento = false;
    }
  }

  Future<void> avancar() async {
    if (_descartado ||
        _operacaoEmAndamento ||
        _fase != FaseTreino.feedback ||
        _tentativaId == null) {
      return;
    }

    _operacaoEmAndamento = true;
    try {
      if (_indiceEtapa + 1 < totalEtapas) {
        _indiceEtapa++;
        _opcaoEscolhida = null;
        _embaralharOpcoesDaEtapa();
        _fase = FaseTreino.conversa;
        _notificar();
        return;
      }

      final resultado = await _tentativaRepository.concluir(
        tentativaId: _tentativaId!,
      );
      if (_descartado) {
        return;
      }
      _resultado = resultado;
      _fase = FaseTreino.resumo;
      _notificar();
    } catch (_) {
      if (!_descartado) {
        _definirErro('Não foi possível concluir o treino.');
      }
    } finally {
      _operacaoEmAndamento = false;
    }
  }

  Future<void> sair() async {
    if (_descartado || _operacaoEmAndamento) {
      return;
    }

    if ((_fase == FaseTreino.conversa ||
            _fase == FaseTreino.feedback ||
            _fase == FaseTreino.erro) &&
        _tentativaId != null) {
      _operacaoEmAndamento = true;
      try {
        await _tentativaRepository.abandonar(_tentativaId!);
        if (_descartado) {
          return;
        }
      } catch (_) {
        if (!_descartado) {
          _definirErro('Não foi possível sair do treino.');
        }
        return;
      } finally {
        _operacaoEmAndamento = false;
      }
    }

    if (_descartado) {
      return;
    }
    _limparEstado();
    _notificar();
  }

  Future<void> refazer() async {
    final usuarioId = _usuarioIdAtual;
    final cenarioId = _cenarioIdAtual;
    if (usuarioId == null || cenarioId == null) {
      return;
    }
    await iniciar(usuarioId: usuarioId, cenarioId: cenarioId);
  }

  void _embaralharOpcoesDaEtapa() {
    final opcoes = List<Opcao>.of(_cenario!.mensagens[_indiceEtapa].opcoes);
    opcoes.shuffle(_random);
    _opcoesExibidas = List.unmodifiable(opcoes);
  }

  void _limparDadosTreino() {
    _cenario = null;
    _opcoesExibidas = const [];
    _escolhidas.clear();
    _opcaoEscolhida = null;
    _resultado = null;
    _mensagemErro = null;
    _tentativaId = null;
    _indiceEtapa = 0;
  }

  void _limparEstado() {
    _limparDadosTreino();
    _usuarioIdAtual = null;
    _cenarioIdAtual = null;
    _fase = FaseTreino.inativo;
  }

  void _definirErro(String mensagem) {
    _fase = FaseTreino.erro;
    _mensagemErro = mensagem;
    _notificar();
  }

  void _notificar() {
    if (!_descartado) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
