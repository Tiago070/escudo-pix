import 'mensagem.dart';
import 'opcao.dart';

class MensagemComOpcoes {
  const MensagemComOpcoes({required this.mensagem, required this.opcoes});

  final Mensagem mensagem;
  final List<Opcao> opcoes;
}
