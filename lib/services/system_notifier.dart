import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notificaciones del teléfono (barra de notificaciones), como WhatsApp.
/// Por ahora son locales: funcionan mientras la app esté abierta o en segundo plano.
/// Con la app totalmente cerrada hará falta push (Firebase Blaze + Cloud Function).
class SystemNotifier {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// true cuando el teléfono ya recibe push de verdad (no hace falta avisar localmente).
  static bool pushEnabled = false;

  static bool _ready = false;
  static int _id = 0;
  static AppLifecycleState _state = AppLifecycleState.resumed;

  /// true cuando la app no está a la vista (minimizada o bloqueada).
  static bool get inBackground => _state != AppLifecycleState.resumed;

  static Future<void> init(void Function(String? payload) onTap) async {
    if (_ready) return;
    try {
      WidgetsBinding.instance.addObserver(_LifecycleWatcher());

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
        onDidReceiveNotificationResponse: (r) => onTap(r.payload),
      );
      _ready = true;
    } catch (e) {
      debugPrint("No se pudieron iniciar las notificaciones: $e");
    }
  }

  /// Pide permiso al usuario (Android 13+ y iPhone).
  static Future<void> requestPermission() async {
    if (!_ready) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint("No se pudo pedir permiso de notificaciones: $e");
    }
  }

  static Future<void> show({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_ready) return;
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'pawmatch_main',
          'Mensajes, likes y matches',
          channelDescription: 'Avisos de PawMatch',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        ),
      );
      await _plugin.show(_id++, title, body, details, payload: payload);
    } catch (e) {
      debugPrint("No se pudo mostrar la notificación: $e");
    }
  }
}

class _LifecycleWatcher with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    SystemNotifier._state = state;
  }
}
