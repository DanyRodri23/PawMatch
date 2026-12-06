import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/cloudinary_service.dart';
import '../../services/discover_service.dart';
import '../../services/park_review_service.dart';
import '../../services/report_service.dart';
import '../../theme/app_theme.dart';

/// Calificaciones y reseñas de la comunidad para un parque.
class ParkReviewsSection extends StatefulWidget {
  final String parkId;

  const ParkReviewsSection({super.key, required this.parkId});

  @override
  State<ParkReviewsSection> createState() => _ParkReviewsSectionState();
}

class _ParkReviewsSectionState extends State<ParkReviewsSection> {
  List<ParkReview> reviews = [];
  bool loading = true;

  String? get _me => DiscoverService.myUid;

  ParkReview? get _mine {
    final me = _me;
    if (me == null) return null;
    for (final r in reviews) {
      if (r.uid == me) return r;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await ParkReviewService.load(widget.parkId);
    if (!mounted) return;
    setState(() {
      reviews = list;
      loading = false;
    });
  }

  void _snack(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  double get _avg {
    if (reviews.isEmpty) return 0;
    return reviews.fold<int>(0, (a, r) => a + r.rating) / reviews.length;
  }

  String _date(DateTime? d) {
    if (d == null) return "";
    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/${d.year}";
  }

  Widget _stars(num value, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final on = value >= i + 0.75;
        final half = !on && value >= i + 0.25;
        return Icon(
          on
              ? Icons.star_rounded
              : (half ? Icons.star_half_rounded : Icons.star_outline_rounded),
          color: Colors.amber,
          size: size,
        );
      }),
    );
  }

  // ------------------------------------------------------ escribir reseña

  Future<void> _write() async {
    final mine = _mine;
    int rating = mine?.rating ?? 0;
    final textC = TextEditingController(text: mine?.text ?? "");
    final photos = <String>[...(mine?.photos ?? <String>[])];
    bool saving = false;
    bool uploading = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16161C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          Future<void> pick() async {
            if (photos.length >= 3 || uploading) return;
            final x = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
              maxWidth: 1600,
            );
            if (x == null) return;
            setLocal(() => uploading = true);
            final url = await CloudinaryService.uploadImage(File(x.path));
            setLocal(() {
              uploading = false;
              if (url != null) photos.add(url);
            });
            if (url == null) _snack("No se pudo subir la foto.");
          }

          Future<void> publish() async {
            if (rating < 1) {
              _snack("Elige de 1 a 5 estrellas.");
              return;
            }
            setLocal(() => saving = true);
            final ok = await ParkReviewService.save(
              parkId: widget.parkId,
              rating: rating,
              text: textC.text,
              photos: photos,
            );
            if (!ctx.mounted) return;
            if (ok) {
              Navigator.pop(ctx);
              _snack("Tu reseña se publicó. ¡Gracias!");
              _load();
            } else {
              setLocal(() => saving = false);
              _snack("No se pudo publicar la reseña. Intenta de nuevo.");
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              20,
              22,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Tu reseña",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: () => setLocal(() => rating = i + 1),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            i < rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: Colors.amber,
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: textC,
                    maxLines: 4,
                    maxLength: 400,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText:
                          "Cuenta cómo es el parque: cercas, agua, limpieza, seguridad…",
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF0B0B0F),
                      counterStyle: const TextStyle(color: Colors.white38),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ...photos.map(
                        (u) => Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                u,
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 76,
                                  height: 76,
                                  color: Colors.white12,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 2,
                              right: 2,
                              child: GestureDetector(
                                onTap: () => setLocal(() => photos.remove(u)),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.black87,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (photos.length < 3)
                        GestureDetector(
                          onTap: pick,
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B0B0F),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: uploading
                                ? const Center(
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                  )
                                : const Icon(Icons.add_a_photo_outlined,
                                    color: Colors.white54),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Puedes agregar hasta 3 fotos del parque.",
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: (saving || uploading) ? null : publish,
                      child: saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              mine == null ? "Publicar reseña" : "Guardar cambios",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    textC.dispose();
  }

  Future<void> _deleteMine() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Borrar mi reseña"),
        content: const Text("¿Seguro que quieres borrar tu reseña?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Borrar"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final done = await ParkReviewService.deleteMine(widget.parkId);
    if (!mounted) return;
    if (done) {
      _load();
    } else {
      _snack("No se pudo borrar la reseña.");
    }
  }

  Future<void> _report(ParkReview r) async {
    final ok = await ReportService.send(
      reportedUid: r.uid,
      reason: "Reseña inapropiada en parque ${widget.parkId}",
    );
    _snack(ok
        ? "Reporte enviado. Gracias por avisarnos."
        : "No se pudo enviar el reporte. Intenta más tarde.");
  }

  void _zoom(String url) {
    showDialog(
      context: context,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: Container(
          color: Colors.black,
          child: InteractiveViewer(
            child: Center(child: Image.network(url, fit: BoxFit.contain)),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ pantalla

  Widget _reviewCard(ParkReview r) {
    final mine = r.uid == _me;
    final name = r.userName.isEmpty ? "Usuario" : r.userName;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16161C),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.accent.withValues(alpha: 0.3),
                child: Text(
                  String.fromCharCode(name.runes.first).toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mine ? "$name (tú)" : name,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    if (r.petName.isNotEmpty)
                      Text(
                        "Dueño de ${r.petName}",
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12),
                      ),
                  ],
                ),
              ),
              if (mine)
                IconButton(
                  onPressed: _deleteMine,
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.white38, size: 22),
                )
              else
                IconButton(
                  onPressed: () => _report(r),
                  icon: const Icon(Icons.flag_outlined,
                      color: Colors.white38, size: 22),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _stars(r.rating, size: 16),
              const SizedBox(width: 8),
              Text(_date(r.createdAt),
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
          if (r.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              r.text,
              style: const TextStyle(
                  color: Colors.white70, height: 1.4, fontSize: 14.5),
            ),
          ],
          if (r.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: r.photos
                  .map(
                    (u) => GestureDetector(
                      onTap: () => _zoom(u),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          u,
                          width: 86,
                          height: 86,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 86,
                            height: 86,
                            color: Colors.white12,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mine = _mine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Reseñas de la comunidad",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        if (reviews.isNotEmpty)
          Row(
            children: [
              Text(
                _avg.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _stars(_avg, size: 20),
                  Text(
                    "${reviews.length} ${reviews.length == 1 ? "reseña" : "reseñas"}",
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ],
          )
        else if (!loading)
          const Text(
            "Todavía no hay reseñas. ¡Sé la primera persona en calificar este parque!",
            style: TextStyle(color: Colors.white54, height: 1.4),
          ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: AppTheme.accent, width: 1.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: _write,
            icon: const Icon(Icons.rate_review_outlined),
            label: Text(
              mine == null ? "Escribir reseña" : "Editar mi reseña",
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          )
        else
          ...reviews.map(_reviewCard),
      ],
    );
  }
}
