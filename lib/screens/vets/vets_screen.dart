import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/vets_data.dart';
import '../../widgets/park_photo.dart';
import '../parks/park_reviews_section.dart';

const Color _bg = Color(0xFF0B0B0F);
const Color _card = Color(0xFF16161C);
const Color _red = Color(0xFFFF5A6E);
const Color _teal = Color(0xFF2DD4BF);

const String _disclaimer =
    "Los horarios y teléfonos pueden cambiar. Confirma antes de ir, sobre todo en una emergencia.";

const Map<String, Color> _typeColor = {"hospitales": _red, "clinicas": _teal};

/// Etiqueta "24 h" con puntito
class _H24Badge extends StatelessWidget {
  const _H24Badge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.4)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: Color(0xFF4ADE80)),
          SizedBox(width: 5),
          Text("24 h",
              style: TextStyle(
                  color: Color(0xFF4ADE80),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// ───────────── PANTALLA PRINCIPAL ─────────────
class VetsScreen extends StatelessWidget {
  const VetsScreen({super.key});

  int _count(String type) =>
      vetsData[type]!.values.fold<int>(0, (a, l) => a + l.length);

  int _count24(String type) => vetsData[type]!.values.fold<int>(
      0, (a, l) => a + l.where((v) => v["h24"] == true).length);

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(bottom: bottom + 110),
          physics: const BouncingScrollPhysics(),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 4, 22, 0),
              child: Text("Veterinarias",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 6, 22, 18),
              child: Text("Ayuda para tu mascota cuando más la necesita.",
                  style: TextStyle(color: Colors.white54, fontSize: 15)),
            ),

            // Aviso de emergencia
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(colors: [
                  _red.withValues(alpha: 0.28),
                  _red.withValues(alpha: 0.08),
                ]),
                border: Border.all(color: _red.withValues(alpha: 0.35)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.emergency_rounded, color: _red, size: 30),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      "¿Emergencia? Entra a tu provincia y activa el filtro “Abierto 24 horas”.",
                      style: TextStyle(
                          color: Colors.white, height: 1.35, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            _TypeCard(
              icon: Icons.local_hospital_rounded,
              title: "Hospitales",
              sub: "Emergencias, cirugía y hospitalización",
              total: _count("hospitales"),
              h24: _count24("hospitales"),
              type: "hospitales",
              color: _red,
            ),
            _TypeCard(
              icon: Icons.medical_services_rounded,
              title: "Clínicas",
              sub: "Consultas, vacunas y control",
              total: _count("clinicas"),
              h24: _count24("clinicas"),
              type: "clinicas",
              color: _teal,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 6, 24, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Colors.white38, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(_disclaimer,
                        style:
                            TextStyle(color: Colors.white38, fontSize: 12.5)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String title, sub, type;
  final int total, h24;
  final Color color;
  const _TypeCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.type,
    required this.total,
    required this.h24,
    required this.color,
  });

  Widget _pill(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => VetProvincesScreen(type: type, title: title))),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        height: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withValues(alpha: 0.45), const Color(0xFF111116)],
          ),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 10)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                top: -14,
                child: Icon(icon,
                    size: 170, color: Colors.white.withValues(alpha: 0.12)),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5)),
                    const SizedBox(height: 4),
                    Text(sub,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13.5)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _pill("$total lugares"),
                        const SizedBox(width: 8),
                        _pill("$h24 abiertos 24 h"),
                        const Spacer(),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.black, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ───────────── PROVINCIAS ─────────────
class VetProvincesScreen extends StatelessWidget {
  final String type, title;
  const VetProvincesScreen(
      {super.key, required this.type, required this.title});

  @override
  Widget build(BuildContext context) {
    final data = vetsData[type]!;
    final color = _typeColor[type] ?? _red;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 14, left: 2),
            child: Text("Elige tu provincia",
                style: TextStyle(color: Colors.white54, fontSize: 15)),
          ),
          for (int i = 0; i < vetProvinces.length; i++)
            Builder(builder: (context) {
              final prov = vetProvinces[i];
              final list = data[prov] ?? const [];
              final h24 = list.where((v) => v["h24"] == true).length;
              final empty = list.isEmpty;
              return GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => VetListScreen(
                            type: type, title: title, province: prov))),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                        color: empty
                            ? Colors.white10
                            : color.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: [
                            color.withValues(alpha: empty ? 0.15 : 0.5),
                            color.withValues(alpha: empty ? 0.05 : 0.15),
                          ]),
                        ),
                        child: Center(
                          child: Text("${i + 1}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prov,
                                style: TextStyle(
                                    color: empty ? Colors.white54 : Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  empty
                                      ? "Próximamente"
                                      : "${list.length} ${list.length == 1 ? "lugar" : "lugares"}",
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 13),
                                ),
                                if (h24 > 0) ...[
                                  const SizedBox(width: 10),
                                  const _H24Badge(),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white30, size: 16),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

/// ───────────── LISTA DE UNA PROVINCIA ─────────────
class VetListScreen extends StatefulWidget {
  final String type, title, province;
  const VetListScreen(
      {super.key,
      required this.type,
      required this.title,
      required this.province});

  @override
  State<VetListScreen> createState() => _VetListScreenState();
}

class _VetListScreenState extends State<VetListScreen> {
  bool only24 = false;

  Widget _chip(String label, bool selected, VoidCallback onTap, Color color) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? color : _card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? color : Colors.white12),
          ),
          child: Text(label,
              style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final color = _typeColor[widget.type] ?? _red;
    final all = vetsData[widget.type]![widget.province] ?? const [];
    final n24 = all.where((v) => v["h24"] == true).length;
    final list = only24 ? all.where((v) => v["h24"] == true).toList() : all;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.province,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Text(widget.title,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 10),
          Row(
            children: [
              _chip("Todos (${all.length})", !only24,
                  () => setState(() => only24 = false), color),
              const SizedBox(width: 10),
              _chip("Abierto 24 horas ($n24)", only24,
                  () => setState(() => only24 = true), color),
            ],
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: [
                  Icon(Icons.pets_rounded,
                      color: color.withValues(alpha: 0.5), size: 52),
                  const SizedBox(height: 14),
                  Text(
                    all.isEmpty
                        ? "Aún no tenemos ${widget.title.toLowerCase()} en ${widget.province}.\nPronto agregaremos más."
                        : "No hay lugares 24 horas aquí.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, height: 1.4),
                  ),
                ],
              ),
            ),
          for (final v in list)
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VetDetailScreen(vet: v, type: widget.type))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                color,
                                color.withValues(alpha: 0.5),
                              ]),
                            ),
                            child: vetPhotos["${v["id"]}"] != null
                                ? Image.asset(
                                    vetPhotos["${v["id"]}"]!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                        Icons.local_hospital_rounded,
                                        color: Colors.white,
                                        size: 26),
                                  )
                                : Icon(
                                    widget.type == "hospitales"
                                        ? Icons.local_hospital_rounded
                                        : Icons.medical_services_rounded,
                                    color: Colors.white,
                                    size: 26),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text("${v["name"]}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16.5,
                                  height: 1.2)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Colors.white38, size: 16),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text("${v["location"]}",
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 13.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        ParkRatingText(
                            parkId: "${v["id"]}",
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        const SizedBox(width: 12),
                        if (v["h24"] == true) const _H24Badge(),
                        const Spacer(),
                        Text("Ver más",
                            style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                        Icon(Icons.chevron_right_rounded, color: color),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(_disclaimer,
                style: TextStyle(color: Colors.white38, fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

/// ───────────── DETALLE ─────────────
class VetDetailScreen extends StatelessWidget {
  final Map<String, dynamic> vet;
  final String type;
  const VetDetailScreen({super.key, required this.vet, this.type = "clinicas"});

  String get _query =>
      Uri.encodeComponent("${vet["name"]}, ${vet["location"]}, Costa Rica");

  Future<void> _open(Uri url) async {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _btn(IconData icon, String text, Color c, VoidCallback onTap) =>
      Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: c.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(text,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final color = _typeColor[type] ?? _red;
    final pid = "${vet["placeId"] ?? ""}";
    final isH = type == "hospitales";

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 210,
            backgroundColor: _bg,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, color.withValues(alpha: 0.4), _bg],
                  ),
                ),
                child: Stack(
                  children: [
                    if (vetPhotos["${vet["id"]}"] != null) ...[
                      Positioned.fill(
                        child: Image.asset(
                          vetPhotos["${vet["id"]}"]!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.2),
                                _bg,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    Positioned(
                      right: -20,
                      bottom: -10,
                      child: Icon(
                          isH
                              ? Icons.local_hospital_rounded
                              : Icons.medical_services_rounded,
                          size: 210,
                          color: Colors.white.withValues(alpha: 0.12)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${vet["name"]}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded,
                                color: Colors.amber, size: 17),
                            const SizedBox(width: 4),
                            ParkRatingText(
                                parkId: "${vet["id"]}",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (vet["h24"] == true) const _H24Badge(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(isH ? "Hospital" : "Clínica",
                            style: TextStyle(
                                color: color,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on_rounded,
                                color: color, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text("${vet["location"]}",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Abre el lugar en Google Maps para ver fotos, teléfono y horario actualizado. Las calificaciones y comentarios de aquí son de la comunidad de PawMatch.",
                          style: TextStyle(
                              color: Colors.white54, height: 1.5, fontSize: 13.5),
                        ),
                        if (vet["h24"] == true) ...[
                          const SizedBox(height: 10),
                          const Text("*$_disclaimer",
                              style: TextStyle(
                                  color: Colors.white38,
                                  height: 1.45,
                                  fontSize: 12.5)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _btn(Icons.map_rounded, "Google Maps",
                          const Color(0xFF3B82F6), () {
                        _open(Uri.parse(
                            "https://www.google.com/maps/search/?api=1&query=$_query"
                            "${pid.isNotEmpty ? "&query_place_id=$pid" : ""}"));
                      }),
                      const SizedBox(width: 12),
                      _btn(Icons.navigation_rounded, "Waze",
                          const Color(0xFF22C55E), () {
                        _open(Uri.parse(
                            "https://waze.com/ul?q=$_query&navigate=yes"));
                      }),
                    ],
                  ),
                  const SizedBox(height: 32),
                  ParkReviewsSection(parkId: "${vet["id"]}"),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
