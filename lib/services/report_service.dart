import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'discover_service.dart';

/// Reportes de usuarios. Llegan a la colección "reports" de Firebase,
/// que solo PawMatch puede leer (desde la consola).
class ReportService {
  static const List<String> reasons = [
    "Perfil falso o engañoso",
    "Fotos inapropiadas",
    "Acoso o lenguaje ofensivo",
    "Posible maltrato animal",
    "Estafa o spam",
    "Otro motivo",
  ];

  static Future<bool> send({
    required String reportedUid,
    required String reason,
    String? chatId,
  }) async {
    final me = DiscoverService.myUid;
    if (me == null) return false;

    try {
      await FirebaseFirestore.instance.collection("reports").add({
        "reporter": me,
        "reported": reportedUid,
        "reason": reason,
        if (chatId != null) "chatId": chatId,
        "status": "new",
        "createdAt": FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint("No se pudo enviar el reporte: $e");
      return false;
    }
  }

  /// Muestra los motivos y envía el reporte.
  /// Devuelve null si se canceló, true si se envió y false si falló.
  static Future<bool?> ask(
    BuildContext context, {
    required String reportedUid,
    String? chatId,
  }) async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 20, 22, 4),
              child: Text(
                "¿Qué pasó?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Text(
                "Revisamos cada reporte. La otra persona no sabrá que la reportaste.",
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
            ...reasons.map(
              (r) => ListTile(
                title: Text(r, style: const TextStyle(color: Colors.white)),
                trailing:
                    const Icon(Icons.chevron_right, color: Colors.white38),
                onTap: () => Navigator.pop(context, r),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (reason == null) return null;

    return send(reportedUid: reportedUid, reason: reason, chatId: chatId);
  }
}
