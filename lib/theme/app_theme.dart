import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Color favorito de la persona. Todo lo que antes era rosado usa este color.
class AppTheme {
  static const String _key = "accent_color";

  /// Colores que se pueden elegir en Ajustes.
  static const List<Color> options = [
    Color(0xFFFF4D8D), // rosado
    Color(0xFF3D8BFF), // azul
    Color(0xFF2EC27E), // verde
    Color(0xFF8E6BFF), // morado
    Color(0xFFFF8A3D), // naranja
    Color(0xFF14B8C4), // turquesa
    Color(0xFFE5484D), // rojo
  ];

  static const List<String> names = [
    "Rosado",
    "Azul",
    "Verde",
    "Morado",
    "Naranja",
    "Turquesa",
    "Rojo",
  ];

  static final ValueNotifier<Color> notifier = ValueNotifier(options[0]);

  /// Color principal (botones, corazones, burbujas, etc.).
  static Color get accent => notifier.value;

  /// Versión clarita del color (para fondos y etiquetas con texto negro).
  static Color get accentSoft =>
      Color.lerp(notifier.value, Colors.white, 0.6) ?? notifier.value;

  /// Lee el color guardado en este teléfono.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final v = prefs.getInt(_key);
      if (v != null) notifier.value = Color(v);
    } catch (_) {}
  }

  static Future<void> set(Color c) async {
    notifier.value = c;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, c.toARGB32());
    } catch (_) {}
  }
}
