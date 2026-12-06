import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/chats_data.dart';
import 'in_app_notifier.dart';
import 'location_service.dart';
import 'system_notifier.dart';
import '../data/likes_data.dart';
import '../data/matches_data.dart';
import '../data/pet_profile_data.dart';
import '../data/user_profile_data.dart';

/// Mascotas reales en Firebase.
///
/// - `pets/{uid}`      → perfil PÚBLICO de la mascota (+ datos públicos del dueño).
///                       Nunca lleva la cédula ni el selfie del dueño.
/// - `swipes/{de}_{a}` → un "me gusta" (liked: true) o "no" (liked: false).
/// - `matches/{a}_{b}` → match cuando los dos se gustaron (ids ordenados).
class DiscoverService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String? get myUid => FirebaseAuth.instance.currentUser?.uid;

  // ---------------------------------------------------------------
  // PUBLICAR MI MASCOTA
  // ---------------------------------------------------------------

  /// Campos de la mascota que otros usuarios pueden ver.
  static const List<String> _publicPetFields = [
    "name", "age", "ageType", "birthDate", "gender", "isPureBreed", "breed",
    "pedigree", "pedigreeStatus", "pedigreeCertificate",
    "vaccinated", "vaccineStatus", "vaccineCard",
    "size", "energy", "neutered", "goodWith",
    "hideAge", "hideDistance", "smartPhotos",
    "location", "images", "videos", "traits", "description", "lookingFor",
  ];

  static Future<void> publish() async {
    final uid = myUid;
    if (uid == null) return;
    final pet = PetProfileData.pet;
    if (pet["profileCompleted"] != true) return;

    try {
      final user = UserProfileData.user;
      final data = <String, dynamic>{};
      for (final k in _publicPetFields) {
        if (pet.containsKey(k) && pet[k] != null) data[k] = pet[k];
      }

      // "approved" solo lo pone PawMatch (consola/administrador), nunca la app.
      // Si ya está aprobado en el servidor, al omitirlo se conserva.
      if (data["pedigreeStatus"] == "approved") data.remove("pedigreeStatus");
      if (data["vaccineStatus"] == "approved") data.remove("vaccineStatus");

      // Provincia y punto aproximado (nunca la ubicación exacta).
      final prov = "${user["province"] ?? ""}";
      if (prov.isNotEmpty) data["location"] = "$prov, Costa Rica";
      if (user["approxLat"] is num && user["approxLon"] is num) {
        data["approxLat"] = user["approxLat"];
        data["approxLon"] = user["approxLon"];
      }

      data["uid"] = uid;
      data["active"] = true;
      data["owner"] = {
        "name": user["name"] ?? "",
        "images": user["images"] is List ? user["images"] : <String>[],
        if (user["verifyStatus"] != "approved")
          "verifyStatus": user["verifyStatus"] ?? "none",
        "province": user["province"] ?? "",
        "city": user["city"] ?? "",
        "bio": user["bio"] ?? "",
        "instagram": user["instagram"] ?? "",
        "age": user["age"],
        "gender": user["gender"],
        "showGender": user["showGender"] != false,
      };
      data["updatedAt"] = FieldValue.serverTimestamp();

      await _db.collection("pets").doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint("No se pudo publicar la mascota: $e");
    }
  }

  // ---------------------------------------------------------------
  // LEER MASCOTAS
  // ---------------------------------------------------------------

  static dynamic _fromFirestore(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is Map) {
      return v.map((k, x) => MapEntry(k.toString(), _fromFirestore(x)));
    }
    if (v is List) return v.map(_fromFirestore).toList();
    return v;
  }

  /// Convierte un documento de `pets` al formato que usa la app.
  static Map<String, dynamic> _toPet(String uid, Map<String, dynamic> raw) {
    final m = Map<String, dynamic>.from(_fromFirestore(raw) as Map);
    m["id"] = uid;
    m["uid"] = uid;
    m["images"] = (m["images"] is List)
        ? (m["images"] as List).map((e) => e.toString()).toList()
        : <String>[];
    m["traits"] = (m["traits"] is List)
        ? (m["traits"] as List).map((e) => e.toString()).toList()
        : <String>[];
    final loc = (m["location"] ?? "").toString();
    final km = LocationService.kmTo(m["approxLat"], m["approxLon"]);
    m["distanceKm"] = km;
    m["distance"] = km != null
        ? LocationService.kmLabel(km)
        : (loc.isEmpty ? "Cerca de ti" : loc);
    m["pedigree"] = m["pedigreeStatus"] == "approved";
    m["vaccinated"] = m["vaccineStatus"] == "approved";
    final owner = m["owner"];
    m["verified"] = owner is Map && owner["verifyStatus"] == "approved";
    return m;
  }

  /// Ids a los que ya les di me gusta o no.
  static Future<Set<String>> _mySwiped() async {
    final uid = myUid;
    if (uid == null) return {};
    final q = await _db.collection("swipes").where("from", isEqualTo: uid).get();
    return q.docs.map((d) => (d.data()["to"] ?? "").toString()).toSet();
  }

  /// Ids que NO deben salir en Descubre: ya les respondí (like o no) o cancelamos match hace menos de 30 días.
  /// Cancelar Match vuelve a mostrarlos pasados 30 días; Bloquear nunca.
  static Future<Set<String>> _hiddenFromDeck() async {
    final uid = myUid;
    if (uid == null) return {};
    final out = <String>{};

    // Mis respuestas: un like siempre se esconde; un "no" solo durante passHideDays.
    final mine = await _db.collection("swipes").where("from", isEqualTo: uid).get();
    final passLimit = DateTime.now().subtract(const Duration(days: passHideDays));
    for (final d in mine.docs) {
      final m = d.data();
      final to = (m["to"] ?? "").toString();
      if (to.isEmpty) continue;
      if (m["liked"] == true) {
        out.add(to);
        continue;
      }
      final at = m["createdAt"];
      final old = at is Timestamp && at.toDate().isBefore(passLimit);
      if (!old) out.add(to);
    }

    final limit = DateTime.now().subtract(const Duration(days: unmatchHideDays));
    final q = await _db
        .collection("unmatches")
        .where("participants", arrayContains: uid)
        .get();
    for (final d in q.docs) {
      final m = d.data();
      final ps = List<String>.from(m["participants"] ?? []);
      final other = ps.firstWhere((p) => p != uid, orElse: () => "");
      if (other.isEmpty) continue;
      final at = m["createdAt"];
      final old = at is Timestamp && at.toDate().isBefore(limit);
      if (m["blocked"] == true || !old) out.add(other);
    }
    return out;
  }

  /// Mascotas que todavía no he visto (sin la mía).
  static Future<List<Map<String, dynamic>>> loadDeck() async {
    final uid = myUid;
    if (uid == null) return [];
    try {
      final swiped = await _hiddenFromDeck();
      final q = await _db
          .collection("pets")
          .where("active", isEqualTo: true)
          .limit(100)
          .get();

      final out = <Map<String, dynamic>>[];
      for (final d in q.docs) {
        if (d.id == uid || swiped.contains(d.id)) continue;
        out.add(_toPet(d.id, d.data()));
      }
      return out;
    } catch (e) {
      debugPrint("No se pudieron cargar las mascotas: $e");
      return [];
    }
  }

  // ---------------------------------------------------------------
  // ME GUSTA / NO / MATCH
  // ---------------------------------------------------------------

  static String matchId(String a, String b) {
    final l = [a, b]..sort();
    return "${l[0]}_${l[1]}";
  }

  /// Guarda mi decisión. Devuelve true si es un MATCH (los dos se gustaron).
  static Future<bool> swipe(String otherUid, {required bool liked}) async {
    final uid = myUid;
    if (uid == null) return false;

    try {
      await _db.collection("swipes").doc("${uid}_$otherUid").set({
        "from": uid,
        "to": otherUid,
        "liked": liked,
        "createdAt": FieldValue.serverTimestamp(),
      });
      if (!liked) return false;

      final back = await _db.collection("swipes").doc("${otherUid}_$uid").get();
      final theyLiked = back.exists && back.data()?["liked"] == true;
      if (!theyLiked) return false;

      await _db.collection("matches").doc(matchId(uid, otherUid)).set({
        "participants": [uid, otherUid],
        "createdAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint("No se pudo guardar el me gusta: $e");
      return false;
    }
  }

  /// ¿Esta mascota ya me dio like? (para marcar "te dio like" en la tarjeta)
  static Future<bool> likedMe(String otherUid) async {
    final uid = myUid;
    if (uid == null) return false;
    try {
      final d = await _db.collection("swipes").doc("${otherUid}_$uid").get();
      return d.exists && d.data()?["liked"] == true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------
  // CARGAR MIS LIKES RECIBIDOS Y MIS MATCHES
  // ---------------------------------------------------------------

  /// Perfil público de una mascota por su id (para abrirlo desde el chat).
  static Future<Map<String, dynamic>?> petById(String uid) async {
    try {
      return await _petById(uid);
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> _petById(String uid) async {
    final d = await _db.collection("pets").doc(uid).get();
    final data = d.data();
    if (data == null) return null;
    return _toPet(d.id, data);
  }

  static StreamSubscription? _inboxSub;
  static StreamSubscription? _matchesSub;
  static StreamSubscription? _likesSub;

  /// Días que se esconde un perfil al que le di "no" (deslizar a la izquierda).
  /// PRUEBAS: 0 (vuelve a salir al actualizar). ANTES DE LANZAR: poner 7.
  static const int passHideDays = 0;

  /// Días que se esconde una persona tras Cancelar Match.
  /// PRUEBAS: 0 (vuelve a salir al instante). ANTES DE LANZAR: poner 30.
  static const int unmatchHideDays = 0;

  static String _img(Map<String, dynamic> pet) {
    final i = pet["images"];
    return (i is List && i.isNotEmpty) ? "${i[0]}" : "";
  }

  /// Id de la mascota cuyo match se acaba de cancelar (por mí o por la otra persona).
  /// El chat abierto lo escucha para avisar "canceló el match".
  static final ValueNotifier<String?> unmatchedPet = ValueNotifier<String?>(null);

  /// Escucha todos mis chats: cuando llega un mensaje, la lista y el aviso se actualizan solos.
  /// Deja de escuchar chats, matches y likes (al cerrar o borrar la cuenta).
  static void stopInbox() {
    _inboxSub?.cancel();
    _matchesSub?.cancel();
    _likesSub?.cancel();
    _inboxSub = null;
    _matchesSub = null;
    _likesSub = null;
  }

  static void startInbox() {
    final uid = myUid;
    _inboxSub?.cancel();
    _matchesSub?.cancel();
    _likesSub?.cancel();
    if (uid == null) return;

    SystemNotifier.requestPermission();

    // Likes que me llegan: aparecen al instante en la pestaña Likes.
    var likesPrimed = false;
    _likesSub = _db
        .collection("swipes")
        .where("to", isEqualTo: uid)
        .where("liked", isEqualTo: true)
        .snapshots()
        .listen((snap) async {
      final primed = likesPrimed;
      likesPrimed = true;
      var changed = false;
      for (final c in snap.docChanges) {
        final from = (c.doc.data()?["from"] ?? "").toString();
        if (from.isEmpty) continue;
        if (c.type == DocumentChangeType.removed) {
          LikesData.receivedLikes.removeWhere((p) => p["id"] == from);
          changed = true;
          continue;
        }
        if (LikesData.receivedLikes.any((p) => p["id"] == from) ||
            MatchesData.matches.any((m) => m["id"] == from) ||
            ChatsData.getChatById(from) != null) {
          continue;
        }
        // Si yo ya le respondí (like o no), no va en Likes.
        try {
          final mine =
              await _db.collection("swipes").doc("${uid}_$from").get();
          if (mine.exists) continue;
        } catch (e) {
          debugPrint("No se pudo revisar si ya respondí: $e");
        }
        final pet = await _petById(from);
        if (pet == null) continue;
        if (LikesData.receivedLikes.any((p) => p["id"] == from)) continue;
        LikesData.receivedLikes.add(pet);
        changed = true;
        if (primed) {
          InAppNotifier.show(AppNotice(
            title: "Nuevo like 💗",
            body: "A ${pet["name"] ?? "una mascota"} le gustó tu perfil",
            image: _img(pet),
          ));
        }
      }
      if (changed) ChatsData.changes.value++;
    }, onError: (e) => debugPrint("Error escuchando likes: $e"));

    // Si la otra persona cancela el match, desaparece aquí al instante.
    var matchesPrimed = false;
    _matchesSub = _db
        .collection("matches")
        .where("participants", arrayContains: uid)
        .snapshots()
        .listen((snap) async {
      final primed = matchesPrimed;
      matchesPrimed = true;
      var gone = false;
      for (final c in snap.docChanges) {
        if (c.type == DocumentChangeType.added) {
          // Match nuevo (lo hizo la otra persona): aparece al instante.
          final ps = List<String>.from(c.doc.data()?["participants"] ?? []);
          final o = ps.firstWhere((p) => p != uid, orElse: () => "");
          if (o.isEmpty || MatchesData.matches.any((m) => m["id"] == o)) {
            continue;
          }
          // Match nuevo con alguien que ya tenía un chat guardado en pantalla:
          // ese chat es viejo (se canceló antes), se empieza de cero.
          if (ChatsData.getChatById(o) != null) {
            if (!primed) continue;
            ChatsData.removeChatById(o);
          }
          final pet = await _petById(o);
          if (pet == null) continue;
          if (MatchesData.matches.any((m) => m["id"] == o)) continue;
          LikesData.receivedLikes.removeWhere((p) => p["id"] == o);
          LikesData.sentLikes.removeWhere((p) => p["id"] == o);
          final at = c.doc.data()?["createdAt"];
          MatchesData.matches.add({
            ...pet,
            "matchDate": at is Timestamp ? at.toDate() : DateTime.now(),
          });
          gone = true;
          if (primed) {
            InAppNotifier.show(AppNotice(
              title: "¡Nuevo match! 🐾",
              body: "Tú y ${pet["name"] ?? "una mascota"} hicieron match",
              image: _img(pet),
              petId: o,
            ));
          }
          continue;
        }
        if (c.type != DocumentChangeType.removed) continue;
        final parts = List<String>.from(c.doc.data()?["participants"] ?? []);
        final other = parts.firstWhere((p) => p != uid, orElse: () => "");
        if (other.isEmpty) continue;
        MatchesData.matches.removeWhere((m) => m["id"] == other);
        ChatsData.removeChatById(other);
        unmatchedPet.value = null;
        unmatchedPet.value = other;
        gone = true;
      }
      if (gone) ChatsData.changes.value++;
    }, onError: (e) => debugPrint("Error escuchando matches: $e"));

    var chatsPrimed = false;
    _inboxSub = _db
        .collection("chats")
        .where("participants", arrayContains: uid)
        .snapshots()
        .listen((snap) async {
      final primed = chatsPrimed;
      chatsPrimed = true;
      var changed = false;
      for (final d in snap.docs) {
        final data = d.data();
        final last = (data["lastMessage"] ?? "").toString();
        if (last.isEmpty) continue;

        final parts = List<String>.from(data["participants"] ?? []);
        final other = parts.firstWhere((p) => p != uid, orElse: () => "");
        if (other.isEmpty) continue;

        var chat = ChatsData.getChatById(other);
        if (chat == null) {
          final pet = await _petById(other);
          if (pet == null) continue;
          ChatsData.createChat(pet);
          chat = ChatsData.getChatById(other);
          if (chat == null) continue;
          final idx = MatchesData.matches.indexWhere((m) => m["id"] == other);
          if (idx >= 0) {
            chat["matchDate"] = MatchesData.matches[idx]["matchDate"];
            MatchesData.matches.removeAt(idx);
          }
        } else {
          MatchesData.matches.removeWhere((m) => m["id"] == other);
        }

        final unreadMap = data["unread"];
        final unread =
            (unreadMap is Map && unreadMap[uid] is num) ? (unreadMap[uid] as num).toInt() : 0;
        final prevUnread = (chat["unread"] is num) ? (chat["unread"] as num).toInt() : 0;
        if (primed &&
            unread > prevUnread &&
            data["lastSender"] != uid &&
            InAppNotifier.activeChatId != other) {
          InAppNotifier.show(AppNotice(
            title: "${chat["name"] ?? "Nuevo mensaje"}",
            body: last,
            image: "${chat["image"] ?? ""}",
            petId: other,
          ));
        }
        final at = data["updatedAt"];
        final when = at is Timestamp ? at.toDate() : DateTime.now();

        final typingMap = data["typing"];
        chat["typing"] = typingMap is Map && typingMap[other] == true;
        chat["lastMessage"] = last;
        chat["unread"] = unread;
        chat["updatedAt"] = when;
        chat["time"] =
            "${when.hour}:${when.minute.toString().padLeft(2, '0')}";
        changed = true;
      }
      if (changed) ChatsData.changes.value++;
    }, onError: (e) => debugPrint("Error escuchando chats: $e"));
  }

  static Future<void> loadLikesAndMatches() async {
    final uid = myUid;
    if (uid == null) return;

    LikesData.receivedLikes.clear();
    LikesData.sentLikes.clear();
    MatchesData.matches.clear();
    ChatsData.chats.clear();

    try {
      // Matches
      final ms = await _db
          .collection("matches")
          .where("participants", arrayContains: uid)
          .get();
      final matchedIds = <String>{};
      for (final m in ms.docs) {
        final parts = List<String>.from(m.data()["participants"] ?? []);
        final other = parts.firstWhere((p) => p != uid, orElse: () => "");
        if (other.isEmpty) continue;
        matchedIds.add(other);
        final pet = await _petById(other);
        if (pet == null) continue;
        final at = m.data()["createdAt"];
        final matchDate = at is Timestamp ? at.toDate() : DateTime.now();

        // ¿Ya hay conversación con mensajes? Entonces va a "Mensajes", no a "Nuevos matches".
        final msgs = await _db
            .collection("chats")
            .doc(m.id)
            .collection("messages")
            .orderBy("createdAt", descending: true)
            .limit(50)
            .get();

        if (msgs.docs.isNotEmpty) {
          final last = msgs.docs.first.data();
          final unread = msgs.docs
              .where((d) =>
                  d.data()["senderId"] != uid && d.data()["seen"] != true)
              .length;
          ChatsData.createChat(pet);
          final chat = ChatsData.getChatById(pet["id"]);
          if (chat != null) {
            chat["lastMessage"] = (last["text"] ?? "").toString();
            chat["unread"] = unread;
            chat["matchDate"] = matchDate;
            chat["time"] = "";
          }
        } else {
          MatchesData.matches.add({...pet, "matchDate": matchDate});
        }
      }

      // Likes que recibí y aún no respondí
      final swiped = await _mySwiped();
      final recv = await _db
          .collection("swipes")
          .where("to", isEqualTo: uid)
          .where("liked", isEqualTo: true)
          .get();
      for (final d in recv.docs) {
        final from = (d.data()["from"] ?? "").toString();
        if (from.isEmpty || swiped.contains(from) || matchedIds.contains(from)) {
          continue;
        }
        final pet = await _petById(from);
        if (pet != null) LikesData.receivedLikes.add(pet);
      }
    } catch (e) {
      debugPrint("No se pudieron cargar likes y matches: $e");
    }
  }
}
