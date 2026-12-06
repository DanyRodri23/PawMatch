import 'package:flutter/material.dart';

/// Pantalla de planes Premium (por ahora solo diseño: el pago real
/// con App Store / Google Play se conecta antes del lanzamiento).
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const PremiumScreen(),
      ),
    );
  }

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _Plan {
  final String title;
  final String price; // precio por semana (texto de ejemplo)
  final String total;
  final String? tag;
  final String? save;
  const _Plan(this.title, this.price, this.total, {this.tag, this.save});
}

class _PremiumScreenState extends State<PremiumScreen> {
  static const Color _gold = Color(0xFFE9B400);

  // Precios de EJEMPLO: se ajustan antes del lanzamiento.
  static const List<_Plan> _plans = [
    _Plan("1 semana", "USD 4,00/semana", "USD 4,00", tag: "Popular"),
    _Plan("1 mes", "USD 2,00/semana", "USD 8,00", save: "AHORRA 50 %"),
    _Plan("6 meses", "USD 1,00/semana", "USD 24,00",
        tag: "Mejor oferta", save: "AHORRA 75 %"),
  ];

  static const List<List<String>> _perks = [
    ["Descubre quién te dio like", "Ve y responde a todos los likes."],
    ["Likes ilimitados", "Sin límite diario."],
    ["Retrocede cuando quieras", "Recupera el último perfil que pasaste."],
    ["1 Boost gratis al mes", "Tu mascota aparece primero un rato."],
    ["Filtros avanzados", "Elige con quién quieres conectar."],
    ["Sin anuncios", ""],
  ];

  int sel = 0;

  @override
  Widget build(BuildContext context) {
    final plan = _plans[sel];

    return Scaffold(
      backgroundColor: const Color(0xFF111010),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2A2A2A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    "PawMatch",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _gold,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "PLUS",
                      style: TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                children: [
                  const Text(
                    "Descubre quién te dio like y haz match al instante.",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text("Selecciona un plan",
                      style: TextStyle(color: Colors.white, fontSize: 17)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _plans.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _planCard(i),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        const Text("Incluido con Plus",
                            style: TextStyle(
                                color: Colors.white54,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 14),
                        ..._perks.map(_perk),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                children: [
                  const Text(
                    "Facturación recurrente. Cancela en cualquier momento.",
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF0EEEE),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                "Los pagos estarán disponibles muy pronto."),
                          ),
                        );
                      },
                      child: Text(
                        "Continuar - Total ${plan.total}",
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _planCard(int i) {
    final p = _plans[i];
    final on = i == sel;
    return GestureDetector(
      onTap: () => setState(() => sel = i),
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: on ? _gold : Colors.white12,
            width: on ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.tag ?? "",
                    style: const TextStyle(
                        color: _gold, fontWeight: FontWeight.w700),
                  ),
                ),
                if (on) const Icon(Icons.check, color: _gold),
              ],
            ),
            Text(p.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(p.price,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            if (p.save != null)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(p.save!,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _perk(List<String> p) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, color: Colors.white, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p[0],
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
                if (p[1].isNotEmpty)
                  Text(p[1],
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
