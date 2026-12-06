import 'dart:async';

import 'package:flutter/material.dart';

import 'system_notifier.dart';

/// Un aviso que se muestra arriba de la pantalla mientras la app está abierta.
class AppNotice {
  final String title;
  final String body;
  final String image;

  /// Id de la mascota a la que lleva el aviso (null = solo informa).
  final String? petId;

  AppNotice({
    required this.title,
    required this.body,
    this.image = "",
    this.petId,
  });
}

/// Avisos dentro de la app (mensajes, likes y matches nuevos).
class InAppNotifier {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final ValueNotifier<AppNotice?> current =
      ValueNotifier<AppNotice?>(null);

  /// Id de la mascota con la que tengo el chat abierto (no se avisa de sus mensajes).
  static String? activeChatId;

  static Timer? _timer;

  static void show(AppNotice notice) {
    // App minimizada o bloqueada: notificación del teléfono (como WhatsApp).
    if (SystemNotifier.inBackground) {
      if (SystemNotifier.pushEnabled) return; // el push ya lo avisa
      SystemNotifier.show(
        title: notice.title,
        body: notice.body,
        payload: notice.petId,
      );
      return;
    }
    current.value = notice;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 4), dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    current.value = null;
  }
}
