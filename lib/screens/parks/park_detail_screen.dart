import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/favorite_button.dart';
import '../../widgets/park_photo.dart';
import 'park_reviews_section.dart';

class ParkDetailScreen extends StatelessWidget {
  final Map<String, dynamic> park;

  const ParkDetailScreen({
    super.key,
    required this.park,
  });

  String get _query =>
      Uri.encodeComponent("${park["name"]}, ${park["location"]}, Costa Rica");

  Future<void> _openGoogleMaps() async {
    final pid = "${park["placeId"] ?? ""}";
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$_query"
      "${pid.isNotEmpty ? "&query_place_id=$pid" : ""}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWaze() async {
    final Uri url = Uri.parse("https://waze.com/ul?q=$_query&navigate=yes");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: CustomScrollView(
        slivers: [

          /// HERO IMAGE
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.black,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FavoriteButton(kind: "park", item: park, size: 40),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: ParkPhoto(url: "${park["image"] ?? ""}"),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// TITLE
                  Text(
                    park["name"],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [

                      const Icon(
                        Icons.location_on,
                        color: Colors.greenAccent,
                        size: 18,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          park["location"],
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [

                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 18,
                      ),

                      const SizedBox(width: 6),

                      ParkRatingText(
                        parkId: "${park["id"]}",
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 20),

                      Text(
                        "${park["size"]}",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  /// INFO
                  Text(
                    "Las calificaciones, comentarios y fotos de este parque los comparte la comunidad de PawMatch. Para ver fotos y horarios actualizados, abre el parque en Google Maps.",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// MAP BUTTONS
                  Row(
                    children: [

                      Expanded(
                        child: GestureDetector(
                          onTap: _openGoogleMaps,
                          child: Container(
                            height: 55,
                            decoration: BoxDecoration(
                              color: Colors.blueAccent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: Text(
                                "Cómo llegar · Google Maps",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: GestureDetector(
                          onTap: _openWaze,
                          child: Container(
                            height: 55,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: Text(
                                "Waze",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  /// RESEÑAS
                  ParkReviewsSection(parkId: "${park["id"]}"),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}