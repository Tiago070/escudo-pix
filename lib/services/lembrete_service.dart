import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum Frequencia { diaria, semanal }

abstract class LembreteService {
  Future<bool> solicitarPermissao();
  Future<void> agendar(Frequencia frequencia, String texto);
  Future<void> cancelar();
}

class LembreteServiceNulo implements LembreteService {
  const LembreteServiceNulo();

  @override
  Future<bool> solicitarPermissao() async => true;

  @override
  Future<void> agendar(Frequencia frequencia, String texto) async {}

  @override
  Future<void> cancelar() async {}
}

class LembreteServicePlugin implements LembreteService {
  LembreteServicePlugin({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _idNotificacao = 1001;
  static const String _idCanal = 'lembretes';
  static const String _nomeCanal = 'Lembretes de treino';
  static const String _fuso = 'America/Sao_Paulo';
  static const int _hora = 10;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _inicializado = false;

  Future<void> _garantirInicializado() async {
    if (_inicializado) {
      return;
    }
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_fuso));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );
    _inicializado = true;
  }

  @override
  Future<bool> solicitarPermissao() async {
    await _garantirInicializado();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final concedida = await android?.requestNotificationsPermission();
    return concedida ?? true;
  }

  NotificationDetails get _detalhes => const NotificationDetails(
        android: AndroidNotificationDetails(
          _idCanal,
          _nomeCanal,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

  tz.TZDateTime _proximaOcorrencia(Frequencia frequencia) {
    final agora = tz.TZDateTime.now(tz.local);
    var agendado = tz.TZDateTime(
      tz.local,
      agora.year,
      agora.month,
      agora.day,
      _hora,
    );
    if (!agendado.isAfter(agora)) {
      agendado = agendado.add(const Duration(days: 1));
    }
    if (frequencia == Frequencia.semanal) {
      while (agendado.weekday != DateTime.monday) {
        agendado = agendado.add(const Duration(days: 1));
      }
    }
    return agendado;
  }

  @override
  Future<void> agendar(Frequencia frequencia, String texto) async {
    await _garantirInicializado();
    final componente = frequencia == Frequencia.diaria
        ? DateTimeComponents.time
        : DateTimeComponents.dayOfWeekAndTime;
    await _plugin.zonedSchedule(
      id: _idNotificacao,
      title: 'Escudo Pix',
      body: texto,
      scheduledDate: _proximaOcorrencia(frequencia),
      notificationDetails: _detalhes,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: componente,
    );
  }

  @override
  Future<void> cancelar() async {
    await _garantirInicializado();
    await _plugin.cancel(id: _idNotificacao);
  }
}
