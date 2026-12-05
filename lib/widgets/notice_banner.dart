import 'package:flutter/material.dart';

import '../data/chats_data.dart';
import '../data/matches_data.dart';
import '../screens/chats/chat_detail_page.dart';
import '../services/in_app_notifier.dart';

/// Banner que baja desde arriba cuando llega un mensaje, like o match.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key});

  void _open(AppNotice n) {
    InAppNotifier.dismiss();
    openChat(n.petId);
  }

  /// Abre el chat con esa mascota (desde el banner o desde una notificación del teléfono).
  static void openChat(String? id) {
    if (id == null) return;

    Map<String, dynamic>? pet;
    final chat = ChatsData.getChatById(id);
    if (chat != null && chat["petData"] is Map) {
      pet = Map<String, dynamic>.from(chat["petData"] as Map);
    } else {
      for (final m in MatchesData.matches) {
        if (m["id"] == id) pet = m;
      }
    }
    if (pet == null) return;

    final images = pet["images"];
    final image = (images is List && images.isNotEmpty) ? "${images[0]}" : "";

    InAppNotifier.navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          name: "${pet!["name"] ?? ""}",
          image: image,
          fromMatch: false,
          matchPet: pet,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppNotice?>(
      valueListenable: InAppNotifier.current,
      builder: (context, n, _) {
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -1),
                  end: Offset.zero,
                ).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: n == null
                  ? const SizedBox.shrink(key: ValueKey("none"))
                  : Padding(
                      key: ValueKey("${n.title}${n.body}"),
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Material(
                        color: Colors.transparent,
                        child: GestureDetector(
                          onTap: () => _open(n),
                          onVerticalDragEnd: (_) => InAppNotifier.dismiss(),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E25),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black54,
                                  blurRadius: 18,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: const Color(0xFF2A2A33),
                                  backgroundImage: n.image.startsWith("http")
                                      ? NetworkImage(n.image)
                                      : null,
                                  child: n.image.startsWith("http")
                                      ? null
                                      : const Icon(Icons.pets,
                                          color: Colors.white54),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        n.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        n.body,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
