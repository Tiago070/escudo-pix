import 'cenario.dart';
import 'mensagem_com_opcoes.dart';
import 'sinal_alerta.dart';
import 'tipo_golpe.dart';

class CenarioCompleto {
  const CenarioCompleto({
    required this.cenario,
    required this.tipoGolpe,
    required this.mensagens,
    required this.sinais,
  });

  final Cenario cenario;
  final TipoGolpe tipoGolpe;
  final List<MensagemComOpcoes> mensagens;
  final List<SinalAlerta> sinais;
}
