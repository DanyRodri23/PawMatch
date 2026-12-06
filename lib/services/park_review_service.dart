import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/pet_profile_data.dart';
import '../data/user_profile_data.dart';
import 'discover_service.dart';

class ParkStat {
  final double avg;
  final int count;
  const ParkStat(this.avg, this.count);
}

class ParkReview {
  final String id;
  final String parkId;
  final String uid;
  final String userName;
  final String petName;
  final int rating;
  final String text;
  final List<String> photos;
  final DateTime? createdAt;

  const ParkReview({
    required this.id,
    required this.parkId,
    required this.uid,
    required this.userName,
    required this.petName,
    required this.rating,
    required this.text,
    required this.photos,
    required this.createdAt,
  });

  static ParkReview fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final at = m["createdAt"];
    return ParkReview(
      id: d.id,
      parkId: "${m["parkId"] ?? ""}",
      uid: "${m["uid"] ?? ""}",
      userName: "${m["userName"] ?? ""}",
      petName: "${m["petName"] ?? ""}",
      rating: (m["rating"] is num) ? (m["rating"] as num).toInt() : 0,
      text: "${m["text"] ?? ""}",
      photos: (m["photos"] is List)
          ? (m["photos"] as List).map((e) => e.toString()).toList()
          : <String>[],
      createdAt: at is Timestamp ? at.toDate() : null,
    );
  }
}

/// Calificaciones y reseñas de los parques (colección "parkReviews").
/// Un documento por persona y parque: "{parkId}_{uid}".
class ParkReviewService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Promedio y cantidad de reseñas por parque.
  static final ValueNotifier<Map<String, ParkStat>> stats =
      ValueNotifier<Map<String, ParkStat>>({});

  static DateTime? _loadedAt;

  /// Carga los promedios (como mucho cada 2 minutos).
  static Future<void> ensureLoaded({bool force = false}) async {
    final last = _loadedAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 2)) {
      return;
    }
    _loadedAt = DateTime.now();

    try {
      final snap = await _db.collection("parkReviews").get();
      final sums = <String, int>{};
      final counts = <String, int>{};

      for (final d in snap.docs) {
        final m = d.data();
        final pid = "${m["parkId"] ?? ""}";
        final r = m["rating"];
        if (pid.isEmpty || r is! num) continue;
        sums[pid] = (sums[pid] ?? 0) + r.toInt();
        counts[pid] = (counts[pid] ?? 0) + 1;
      }

      stats.value = {
        for (final pid in counts.keys)
          pid: ParkStat(sums[pid]! / counts[pid]!, counts[pid]!),
      };
    } catch (e) {
      debugPrint("No se pudieron cargar las calificaciones: $e");
      _loadedAt = null;
    }
  }

  static String docId(String parkId, String uid) => "${parkId}_$uid";

  /// Reseñas de un parque (las más nuevas primero).
  static Future<List<ParkReview>> load(String parkId) async {
    try {
      final snap = await _db
          .collection("parkReviews")
          .where("parkId", isEqualTo: parkId)
          .get();
      final list = snap.docs.map(ParkReview.fromDoc).toList();
      list.sort((a, b) {
        final x = a.createdAt ?? DateTime.now();
        final y = b.createdAt ?? DateTime.now();
        return y.compareTo(x);
      });
      return list;
    } catch (e) {
      debugPrint("No se pudieron cargar las reseñas: $e");
      return [];
    }
  }

  /// Crea o actualiza MI reseña de este parque.
  static Future<bool> save({
    required String parkId,
    required int rating,
    required String text,
    required List<String> photos,
  }) async {
    final uid = DiscoverService.myUid;
    if (uid == null) return false;

    try {
      final ref = _db.collection("parkReviews").doc(docId(parkId, uid));
      final old = await ref.get();

      await ref.set({
        "parkId": parkId,
        "uid": uid,
        "userName": "${UserProfileData.user["name"] ?? ""}",
        "petName": "${PetProfileData.pet["name"] ?? ""}",
        "rating": rating,
        "text": text.trim(),
        "photos": photos,
        "createdAt": old.exists
            ? (old.data()?["createdAt"] ?? FieldValue.serverTimestamp())
            : FieldValue.serverTimestamp(),
        "updatedAt": FieldValue.serverTimestamp(),
      });

      await ensureLoaded(force: true);
      return true;
    } catch (e) {
      debugPrint("No se pudo guardar la reseña: $e");
      return false;
    }
  }

  static Future<bool> deleteMine(String parkId) async {
    final uid = DiscoverService.myUid;
    if (uid == null) return false;

    try {
      await _db.collection("parkReviews").doc(docId(parkId, uid)).delete();
      await ensureLoaded(force: true);
      return true;
    } catch (e) {
      debugPrint("No se pudo borrar la reseña: $e");
      return false;
    }
  }
}
