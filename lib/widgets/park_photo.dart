import 'package:flutter/material.dart';

import '../services/park_review_service.dart';
import '../theme/app_theme.dart';

/// Foto de un parque. Si no hay foto (o no carga), muestra una huellita.
class ParkPhoto extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;

  const ParkPhoto({super.key, required this.url, this.height, this.width});

  Widget _placeholder() {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.accent.withValues(alpha: 0.35),
            const Color(0xFF16161C),
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.pets, color: Colors.white24, size: 54),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();

    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}

/// "4.5 (12)" o "Nuevo" si todavía no tiene calificaciones.
class ParkRatingText extends StatefulWidget {
  final String parkId;
  final TextStyle? style;

  const ParkRatingText({super.key, required this.parkId, this.style});

  @override
  State<ParkRatingText> createState() => _ParkRatingTextState();
}

class _ParkRatingTextState extends State<ParkRatingText> {
  @override
  void initState() {
    super.initState();
    ParkReviewService.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, ParkStat>>(
      valueListenable: ParkReviewService.stats,
      builder: (_, map, __) {
        final s = map[widget.parkId];
        final label = s == null
            ? "Nuevo"
            : "${s.avg.toStringAsFixed(1)} (${s.count})";
        return Text(label, style: widget.style);
      },
    );
  }
}
