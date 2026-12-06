import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'discover_service.dart';

enum DeleteResult { ok, needsRecentLogin, failed }

/// Borra la cuenta y todos los datos de la persona en PawMatch.
class AccountService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Borra en lotes los documentos de una consulta.
  static Future<void> _deleteQuery(Query<Map<String, dynamic>> q) async {
    while (true) {
      final snap = await q.limit(300).get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
      if (snap.docs.length < 300) return;
    }
  }

  static Future<DeleteResult> deleteMyAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return DeleteResult.failed;
    final uid = user.uid;

    try {
      // Se dejan de escuchar chats, matches y likes.
      DiscoverService.stopInbox();

      // 1) Chats (primero los mensajes y luego el chat).
      final chats = await _db
          .collection('chats')
          .where('participants', arrayContains: uid)
          .get();
      for (final c in chats.docs) {
        await _deleteQuery(c.reference.collection('messages'));
        await c.reference.delete();
      }

      // 2) Matches.
      await _deleteQuery(
        _db.collection('matches').where('participants', arrayContains: uid),
      );

      // 3) Me gusta / No: los que di y los que recibí.
      await _deleteQuery(_db.collection('swipes').where('from', isEqualTo: uid));
      await _deleteQuery(_db.collection('swipes').where('to', isEqualTo: uid));

      // Mis reseñas de parques.
      await _deleteQuery(
        _db.collection('parkReviews').where('uid', isEqualTo: uid),
      );

      // 4) Perfil público y privado.
      await _db.collection('pets').doc(uid).delete();
      await _db.collection('users').doc(uid).delete();
    } catch (e) {
      debugPrint("No se pudieron borrar los datos: $e");
      return DeleteResult.failed;
    }

    // 5) La cuenta de inicio de sesión (al final, porque ya no habrá permisos).
    try {
      await user.delete();
      return DeleteResult.ok;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return DeleteResult.needsRecentLogin;
      }
      debugPrint("No se pudo borrar la cuenta: $e");
      return DeleteResult.failed;
    } catch (e) {
      debugPrint("No se pudo borrar la cuenta: $e");
      return DeleteResult.failed;
    }
  }
}
