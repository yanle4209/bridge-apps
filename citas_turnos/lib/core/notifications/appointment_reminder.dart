import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../models/appointment.dart';

/// Recordatorio de cada cita: una notificación local programada para
/// unos minutos antes de que empiece. Sin servidor: todo ocurre en el
/// dispositivo, igual que el resto de la app.
class AppointmentReminder {
  AppointmentReminder._();

  static const _channelId = 'recordatorio_cita';
  static const _channelName = 'Recordatorio de citas';

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Inicializa el plugin y la base de zonas horarias. Se llama al
  /// arrancar la app; es barato y no pide permisos.
  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  /// Pide el permiso de notificaciones (obligatorio en Android 13+).
  /// Devuelve `false` si el usuario lo niega.
  static Future<bool> ensurePermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Id de notificación estable por cita: el mismo en cada arranque
  /// para poder reprogramar o cancelar sin acumular avisos. FNV-1a de
  /// 32 bits (String.hashCode no está garantizado entre ejecuciones).
  static int notificationId(String appointmentId) {
    var hash = 0x811c9dc5;
    for (final code in appointmentId.codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  /// Programa el aviso de [appointment] con [minutes] de antelación.
  /// Si la cita ya pasó o está cancelada, en su lugar cancela cualquier
  /// aviso previo: así guardar una edición no deja avisos huérfanos.
  static Future<void> schedule(
    Appointment appointment, {
    required int minutes,
    required bool isEs,
    String businessName = '',
  }) async {
    await init();
    final id = notificationId(appointment.id);
    await _plugin.cancel(id: id);

    final target = appointment.start.subtract(Duration(minutes: minutes));
    if (!target.isAfter(tz.TZDateTime.now(tz.local))) return;
    if (appointment.status == AppointmentStatus.cancelled) return;

    final title = businessName.isEmpty
        ? (isEs ? 'Cita próxima' : 'Upcoming appointment')
        : '${isEs ? 'Cita en' : 'Appointment at'} $businessName';
    final service = appointment.service.trim();
    final body = isEs
        ? (service.isEmpty
              ? 'Tu cita con ${appointment.clientName} empieza en $minutes minutos.'
              : '$service · ${appointment.clientName} empieza en $minutes minutos.')
        : (service.isEmpty
              ? 'Your appointment with ${appointment.clientName} starts in $minutes minutes.'
              : '$service · ${appointment.clientName} starts in $minutes minutes.');

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(target, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.defaultImportance,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Cancela el aviso de una cita (al eliminarla o al cancelarla).
  static Future<void> cancel(Appointment appointment) async {
    await init();
    await _plugin.cancel(id: notificationId(appointment.id));
  }

  /// Cancela todos los avisos de la app. Se usa tras importar un
  /// respaldo: las citas restauradas se reprograman desde cero.
  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  /// Reprograma los avisos de las citas futuras de la agenda.
  /// Llamar al arrancar y tras importar un respaldo.
  static Future<void> rescheduleAll(
    List<Appointment> appointments, {
    required int minutes,
    required bool isEs,
    String businessName = '',
  }) async {
    await init();
    await _plugin.cancelAll();
    final now = DateTime.now();
    for (final appointment in appointments) {
      if (appointment.start.isBefore(now)) continue;
      if (appointment.status == AppointmentStatus.cancelled) continue;
      await schedule(
        appointment,
        minutes: minutes,
        isEs: isEs,
        businessName: businessName,
      );
    }
  }
}
