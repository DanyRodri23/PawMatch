import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Color favorito de la persona. Todo lo que antes era rosado usa este color.
class AppTheme {
  static const String _key = "accent_color";

  /// Colores que se pueden elegir en Ajustes.
  static const List<Color> options = [
    Color(0xFFFF4D8D), // Rosado
    Color(0xFFE5484D), // Rojo
    Color(0xFFFF6B6B), // Coral
    Color(0xFFFF8A3D), // Naranja
    Color(0xFFFFB020), // Ámbar
    Color(0xFFF2C200), // Amarillo
    Color(0xFF9BD61F), // Lima
    Color(0xFF2EC27E), // Verde
    Color(0xFF3DDCB0), // Menta
    Color(0xFF14B8C4), // Turquesa
    Color(0xFF38BDF8), // Celeste
    Color(0xFF3D8BFF), // Azul
    Color(0xFF5B6CFF), // Índigo
    Color(0xFF8E6BFF), // Morado
    Color(0xFFB05CFF), // Violeta
    Color(0xFFD946EF), // Magenta
    Color(0xFFB79CFF), // Lavanda
    Color(0xFFA9744F), // Café
    Color(0xFF8FA3B8), // Gris azulado
    Color(0xFFE8E8EE), // Blanco perla
  ];

  static const List<String> names = [
    "Rosado",
    "Rojo",
    "Coral",
    "Naranja",
    "Ámbar",
    "Amarillo",
    "Lima",
    "Verde",
    "Menta",
    "Turquesa",
    "Celeste",
    "Azul",
    "Índigo",
    "Morado",
    "Violeta",
    "Magenta",
    "Lavanda",
    "Café",
    "Gris azulado",
    "Blanco perla",
  ];

  /// Nombre del color actual (si no está en la lista, "Personalizado").
  static String get currentName {
    final i = options.indexWhere((c) => c.toARGB32() == accent.toARGB32());
    return i < 0 ? "Personalizado" : names[i];
  }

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
