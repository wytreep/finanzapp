import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'finanzapp_channel';
  static const String _channelName = 'FinanzApp Notifications';
  static const String _channelDescription =
      'Notificaciones de recordatorios y alertas de presupuesto';

  Future<void> initialize() async {
    try {
      tz_data.initializeTimeZones();

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );
    } catch (e) {
      throw Exception('Error al inicializar notificaciones: $e');
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    // Handle notification tap - can be extended to navigate to specific screen
  }

  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    try {
      await _notifications.zonedSchedule(
        0,
        'Recordatorio diario',
        'No olvides registrar tus gastos de hoy',
        _nextInstanceOfTime(time),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      throw Exception('Error al programar recordatorio diario: $e');
    }
  }

  Future<void> showBudgetAlert(
    String categoryName,
    double percentUsed,
  ) async {
    try {
      final String message;
      if (percentUsed >= 100) {
        message =
            'Has superado el presupuesto de $categoryName (${percentUsed.toStringAsFixed(0)}%)';
      } else if (percentUsed >= 90) {
        message =
            'Estas cerca del limite en $categoryName (${percentUsed.toStringAsFixed(0)}%)';
      } else {
        message =
            'Has usado el ${percentUsed.toStringAsFixed(0)}% del presupuesto de $categoryName';
      }

      await _notifications.show(
        categoryName.hashCode,
        'Alerta de presupuesto',
        message,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      throw Exception('Error al mostrar alerta de presupuesto: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _notifications.cancelAll();
    } catch (e) {
      throw Exception('Error al cancelar notificaciones: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
