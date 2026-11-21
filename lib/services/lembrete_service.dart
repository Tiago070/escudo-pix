import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum Frequencia { diaria, semanal }

abstract class LembreteService {
  Future<bool> solicitarPermissao();

  Future<void> agendar(Frequencia frequencia, String texto);

  Future<void> cancelar();
}

class LembreteServicePlugin implements LembreteService {
  LembreteServicePlugin({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _idNotificacao = 1;
  static const String _canalId = 'lembretes';
  static const String _canalNome = 'Lembretes de treino';
  static const String _fuso = 'America/Sao_Paulo';
  static const int _hora = 10;
  static const String _titulo = 'Escudo Pix';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _inicializado = false;
  bool _fusoConfigurado = false;

  Future<void> inicializar() async {
    if (_inicializado) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const configuracao = InitializationSettings(android: android);
    await _plugin.initialize(settings: configuracao);
    _inicializado = true;
  }

  void _configurarFuso() {
    if (_fusoConfigurado) return;
    tz_data.initializeTimeZones();
    _fusoConfigurado = true;
  }

  tz.TZDateTime _proximaOcorrencia(Frequencia frequencia) {
    _configurarFuso();
    final localizacao = tz.getLocation(_fuso);
    final agora = tz.TZDateTime.now(localizacao);
    var agendado = tz.TZDateTime(
      localizacao,
      agora.year,
      agora.month,
      agora.day,
      _hora,
    );
    if (frequencia == Frequencia.diaria) {
      if (!agendado.isAfter(agora)) {
        agendado = agendado.add(const Duration(days: 1));
      }
      return agendado;
    }
    while (agendado.weekday != DateTime.monday || !agendado.isAfter(agora)) {
      agendado = agendado.add(const Duration(days: 1));
    }
    return agendado;
  }

  NotificationDetails _detalhes() {
    const android = AndroidNotificationDetails(
      _canalId,
      _canalNome,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    return const NotificationDetails(android: android);
  }

  @override
  Future<bool> solicitarPermissao() async {
    await inicializar();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final concedida = await android?.requestNotificationsPermission();
    return concedida ?? true;
  }

  @override
  Future<void> agendar(Frequencia frequencia, String texto) async {
    await inicializar();
    final quando = _proximaOcorrencia(frequencia);
    final componente = frequencia == Frequencia.diaria
        ? DateTimeComponents.time
        : DateTimeComponents.dayOfWeekAndTime;
    await _plugin.zonedSchedule(
      id: _idNotificacao,
      title: _titulo,
      body: texto,
      scheduledDate: quando,
      notificationDetails: _detalhes(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: componente,
    );
  }

  @override
  Future<void> cancelar() async {
    await inicializar();
    await _plugin.cancel(id: _idNotificacao);
  }
}
