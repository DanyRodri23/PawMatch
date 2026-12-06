import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class IntroVetsScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const IntroVetsScreen({super.key, required this.onFinish});

  @override
  State<IntroVetsScreen> createState() => _IntroVetsScreenState();
}

class _IntroVetsScreenState extends State<IntroVetsScreen> {
  late VideoPlayerController controller;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.asset("assets/videos/vets_intro.mp4");
    controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      controller
        ..play()
        ..setLooping(true)
        ..setVolume(0);
    }).catchError((_) {
      // Si el video no existe todavía, se muestra el fondo oscuro.
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.of(context).padding.bottom;
    const red = Color(0xFFFF5A6E);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (controller.value.isInitialized)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              ),
            ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: bottomSafe + 105,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: red.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.local_hospital_rounded,
                      color: red, size: 30),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Veterinarias",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  "Este es el apartado de Veterinarias, donde podrás llevar a tu mascota cuando se presente una emergencia. Encuentra clínicas y hospitales en las 7 provincias.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: widget.onFinish,
                  child: Container(
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8A98), Color(0xFFFF4D63)],
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        "Ver veterinarias",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
