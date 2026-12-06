import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/vets_data.dart';
import '../parks/park_reviews_section.dart';
import '../../widgets/park_photo.dart';

const Color _bg = Color(0xFF0B0B0F);
const Color _card = Color(0xFF16161C);
const Color _red = Color(0xFFFF5A6E);

const String _disclaimer =
    "Los horarios y teléfonos pueden cambiar. Confirma antes de ir, sobre todo en una emergencia.";

/// Pantalla principal: Clínicas / Hospitales
class VetsScreen extends StatelessWidget {
  const VetsScreen({super.key});

  int _count(String type) => vetsData[type]!
      .values
      .fold<int>(0, (a, l) => a + l.length);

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
              child: Row(
                children: [
                  Icon(Icons.local_hospital_rounded, color: _red, size: 30),
                  SizedBox(width: 10),
                  Text("Veterinarias",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 6, 22, 16),
              child: Text("Ayuda para tu mascota cuando más la necesita.",
                  style: TextStyle(color: Colors.white54, fontSize: 15)),
            ),
            _TypeCard(
              icon: Icons.local_hospital_rounded,
              title: "Hospitales",
              sub: "${_count("hospitales")} hospitales · emergencias y cirugía",
              type: "hospitales",
            ),
            _TypeCard(
              icon: Icons.medical_services_rounded,
              title: "Clínicas",
              sub: "${_count("clinicas")} clínicas · consultas y vacunas",
              type: "clinicas",
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Text(_disclaimer,
                  style: TextStyle(color: Colors.white38, fontSize: 12.5)),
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
  const _TypeCard(
      {required this.icon,
      required this.title,
      required this.sub,
      required this.type});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => VetProvincesScreen(type: type, title: title))),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: _red.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                  color: _red.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(icon, color: _red, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(sub,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Las 7 provincias
class VetProvincesScreen extends StatelessWidget {
  final String type, title;
  const VetProvincesScreen({super.key, required this.type, required this.title});

  @override
  Widget build(BuildContext context) {
    final data = vetsData[type]!;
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
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          for (final prov in vetProvinces)
            Builder(builder: (context) {
              final list = data[prov] ?? const [];
              final h24 = list.where((v) => v["h24"] == true).length;
              return GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => VetListScreen(
                            type: type, title: title, province: prov))),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: _red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prov,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              list.isEmpty
                                  ? "Próximamente"
                                  : "${list.length} ${list.length == 1 ? "lugar" : "lugares"}${h24 > 0 ? " · $h24 abierto(s) 24 h" : ""}",
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white38, size: 16),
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

/// Lista de una provincia, con filtro 24 horas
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

  @override
  Widget build(BuildContext context) {
    final all = vetsData[widget.type]![widget.province] ?? const [];
    final list = only24 ? all.where((v) => v["h24"] == true).toList() : all;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text("${widget.title} · ${widget.province}",
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text("Abierto 24 horas"),
              selected: only24,
              onSelected: (v) => setState(() => only24 = v),
              selectedColor: _red.withValues(alpha: 0.35),
              backgroundColor: _card,
              labelStyle: const TextStyle(color: Colors.white),
              checkmarkColor: Colors.white,
              side: const BorderSide(color: Colors.white12),
            ),
          ),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 50),
              child: Column(
                children: [
                  const Icon(Icons.pets_rounded, color: Colors.white24, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    all.isEmpty
                        ? "Aún no tenemos ${widget.title.toLowerCase()} en ${widget.province}. Pronto agregaremos más."
                        : "No hay lugares 24 horas aquí.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          for (final v in list)
            GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VetDetailScreen(vet: v))),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                          color: _red.withValues(alpha: 0.15),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.local_hospital_rounded,
                          color: _red),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${v["name"]}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.5)),
                          const SizedBox(height: 3),
                          Text("${v["location"]}",
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: Colors.amber, size: 15),
                              const SizedBox(width: 3),
                              ParkRatingText(
                                  parkId: "${v["id"]}",
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12.5)),
                              if (v["h24"] == true) ...[
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _red.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text("24 h",
                                      style: TextStyle(
                                          color: _red,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white38, size: 16),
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

/// Detalle: cómo llegar + reseñas de la comunidad
class VetDetailScreen extends StatelessWidget {
  final Map<String, dynamic> vet;
  const VetDetailScreen({super.key, required this.vet});

  String get _query =>
      Uri.encodeComponent("${vet["name"]}, ${vet["location"]}, Costa Rica");

  Future<void> _open(Uri url) async {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _btn(String text, Color c, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 55,
            decoration:
                BoxDecoration(color: c, borderRadius: BorderRadius.circular(18)),
            child: Center(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pid = "${vet["placeId"] ?? ""}";
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
          backgroundColor: _bg, foregroundColor: Colors.white, elevation: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Text("${vet["name"]}",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on, color: _red, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text("${vet["location"]}",
                    style: const TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 18),
              const SizedBox(width: 6),
              ParkRatingText(
                  parkId: "${vet["id"]}",
                  style: const TextStyle(color: Colors.white)),
              if (vet["h24"] == true) ...[
                const SizedBox(width: 14),
                const Text("Abierto 24 horas*",
                    style: TextStyle(
                        color: _red, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            "Abre el lugar en Google Maps para ver fotos, teléfono y horario actualizado. Las calificaciones y comentarios de aquí son de la comunidad de PawMatch.\n\n*$_disclaimer",
            style: TextStyle(color: Colors.white60, height: 1.55),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _btn("Cómo llegar · Google Maps", Colors.blueAccent, () {
                _open(Uri.parse(
                    "https://www.google.com/maps/search/?api=1&query=$_query"
                    "${pid.isNotEmpty ? "&query_place_id=$pid" : ""}"));
              }),
              const SizedBox(width: 14),
              _btn("Waze", Colors.green, () {
                _open(Uri.parse(
                    "https://waze.com/ul?q=$_query&navigate=yes"));
              }),
            ],
          ),
          const SizedBox(height: 32),
          ParkReviewsSection(parkId: "${vet["id"]}"),
        ],
      ),
    );
  }
}
