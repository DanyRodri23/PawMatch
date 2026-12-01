import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  static final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  /// Crear chat entre 2 usuarios
  static Future<void> createChat({
    required String chatId,
    required List<String> participants,
  }) async {
    final doc =
        _db.collection('chats').doc(chatId);

    final exists =
        await doc.get();

    if (!exists.exists) {
      await doc.set({
        "participants": participants,
        "lastMessage": "",
        "updatedAt":
            FieldValue.serverTimestamp(),
      });
    }
  }

  /// Enviar mensaje
  static Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
    String type = "text",
    String? url,
    int? duration,
    String? messageId,
    Map<String, dynamic>? replyTo,
  }) async {
    final ref = _db.collection('chats').doc(chatId);

    // El id del chat es "uidA_uidB" (ordenados): de ahí salen los participantes.
    // Primero se crea/actualiza el chat (las reglas lo necesitan para
    // permitir los mensajes) y luego se agrega el mensaje.
    final participants =
        chatId.contains('_') ? chatId.split('_') : <String>[senderId];

    final others = participants.where((p) => p != senderId).toList();

    await ref.set({
      "participants": participants,
      "lastMessage": text,
      "lastSender": senderId,
      "updatedAt": FieldValue.serverTimestamp(),
      if (others.isNotEmpty)
        "unread": {others.first: FieldValue.increment(1)},
    }, SetOptions(merge: true));

    final msgRef = messageId != null
        ? ref.collection('messages').doc(messageId)
        : ref.collection('messages').doc();

    await msgRef.set({
      "senderId": senderId,
      "text": text,
      "type": type,
      if (url != null) "url": url,
      if (duration != null) "duration": duration,
      if (replyTo != null) "replyTo": replyTo,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  /// Id nuevo para un mensaje (se crea antes de enviarlo para no duplicarlo).
  static String newMessageId(String chatId) =>
      _db.collection('chats').doc(chatId).collection('messages').doc().id;

  /// Avisa si estoy escribiendo (se ve como "escribiendo…" en el otro teléfono).
  static Future<void> setTyping({
    required String chatId,
    required String uid,
    required bool typing,
  }) async {
    final participants =
        chatId.contains('_') ? chatId.split('_') : <String>[uid];
    await _db.collection('chats').doc(chatId).set({
      "participants": participants,
      "typing": {uid: typing},
    }, SetOptions(merge: true));
  }

  /// Editar un mensaje mío: se ve editado en los dos teléfonos.
  static Future<void> editMessage({
    required String chatId,
    required String messageId,
    required String text,
    bool isLast = false,
  }) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({"text": text, "edited": true});
    if (isLast) {
      await _db
          .collection('chats')
          .doc(chatId)
          .set({"lastMessage": text}, SetOptions(merge: true));
    }
  }

  /// Eliminar para todos: el mensaje queda como "eliminado" en los dos teléfonos.
  static Future<void> deleteForAll({
    required String chatId,
    required String messageId,
    bool isLast = false,
  }) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
      "deleted": true,
      "text": "",
      "type": "text",
      "url": FieldValue.delete(),
      "duration": FieldValue.delete(),
    });
    if (isLast) {
      await _db.collection('chats').doc(chatId).set(
          {"lastMessage": "Se eliminó este mensaje"},
          SetOptions(merge: true));
    }
  }

  /// Eliminar para mí: solo se oculta en mi teléfono (y sigue oculto al reabrir).
  static Future<void> hideForMe({
    required String chatId,
    required String messageId,
    required String uid,
  }) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
      "hiddenFor": FieldValue.arrayUnion([uid]),
    });
  }

  /// Pone en 0 mis mensajes sin leer de este chat.
  static Future<void> clearUnread(String chatId, String uid) async {
    await _db.collection('chats').doc(chatId).set({
      "unread": {uid: 0},
    }, SetOptions(merge: true));
  }

  /// Escuchar el chat completo (para saber si el otro está escribiendo).
  static Stream<DocumentSnapshot<Map<String, dynamic>>> chatDoc(
      String chatId) {
    return _db.collection('chats').doc(chatId).snapshots();
  }

  /// Escuchar mensajes realtime
  static Stream<QuerySnapshot>
      getMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy(
          "createdAt",
          descending: false,
        )
        .snapshots();
  }

  /// Escuchar chats realtime
  static Stream<QuerySnapshot>
      getChats() {
    return _db
        .collection('chats')
        .orderBy(
          "updatedAt",
          descending: true,
        )
        .snapshots();
  }

  /// Deshacer match: borra mensajes, chat y match, y marca "no" de mi parte
  /// para que no vuelvan a aparecerse. Si algún día se hace match otra vez,
  /// la conversación empieza desde cero.
  static Future<void> unmatch({
    required String myUid,
    required String otherUid,
    bool block = false,
  }) async {
    final l = [myUid, otherUid]..sort();
    final id = "${l[0]}_${l[1]}";

    // 1) Aviso "cancelados": los dos se esconden en Descubre 30 días (bloquear: para siempre).
    await _db.collection('unmatches').doc(id).set({
      "participants": [myUid, otherUid],
      "by": myUid,
      "blocked": block,
      "createdAt": FieldValue.serverTimestamp(),
    });

    // 1b) Se borran los likes de los dos: quedan como desconocidos, sin likes viejos pendientes.
    for (final pair in [
      [myUid, otherUid],
      [otherUid, myUid],
    ]) {
      final q = await _db
          .collection('swipes')
          .where('from', isEqualTo: pair[0])
          .where('to', isEqualTo: pair[1])
          .get();
      for (final d in q.docs) {
        await d.reference.delete();
      }
    }

    // 2) Mensajes y chat (solo si el chat existe: un match nuevo sin mensajes no lo tiene)
    final chatRef = _db.collection('chats').doc(id);
    if ((await chatRef.get()).exists) {
      final msgs = chatRef.collection('messages');
      while (true) {
        final snap = await msgs.limit(300).get();
        if (snap.docs.isEmpty) break;
        final batch = _db.batch();
        for (final d in snap.docs) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
      await chatRef.delete();
    }

    // 3) El match
    await _db.collection('matches').doc(id).delete();
  }
}