import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Recordatorio mensual de facturar: una notificación local programada
/// para el día elegido del mes. Sin servidor: todo ocurre en el
/// dispositivo, igual que el resto de la app.
class Reminder {
  Reminder._();

  static const _id = 7700;
  static const _channelId = 'recordatorio_mensual';
  static const _channelName = 'Recordatorio mensual';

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

  /// Programa el aviso para el día [day] de cada mes a las 9:00.
  /// `matchDateTimeComponents` lo hace repetirse solo cada mes, y se
  /// cancela el anterior para que no se acumulen.
  static Future<void> schedule(int day, bool isEs) async {
    await init();
    await _plugin.cancel(id: _id);
    final targetDay = day.clamp(1, 28);
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, targetDay, 9);
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(tz.local, now.year, now.month + 1, targetDay, 9);
    }
    await _plugin.zonedSchedule(
      id: _id,
      title: isEs ? 'Factura Rápida' : 'Quick Invoice',
      body: isEs
          ? 'Es el día $targetDay: ¿ya emitiste las facturas de este mes?'
          : 'It is day $targetDay: have you issued this month’s invoices?',
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.defaultImportance,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
    );
  }

  /// Cancela el aviso programado.
  static Future<void> cancel() async {
    await init();
    await _plugin.cancel(id: _id);
  }
}
