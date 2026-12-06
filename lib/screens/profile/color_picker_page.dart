import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Lista de colores para elegir el color favorito de la app.
class ColorPickerPage extends StatefulWidget {
  const ColorPickerPage({super.key});

  @override
  State<ColorPickerPage> createState() => _ColorPickerPageState();
}

class _ColorPickerPageState extends State<ColorPickerPage> {
  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Color favorito",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottom + 24),
        children: [
          const Text(
            "Selecciona tu color predeterminado para que la aplicación se vea en ese color.",
            style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.35),
          ),
          const SizedBox(height: 20),

          // Vista previa
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF16161C),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pets, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Tu color actual",
                          style:
                              TextStyle(color: Colors.white54, fontSize: 13)),
                      Text(
                        AppTheme.currentName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text("Botón",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AppTheme.options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 18,
              crossAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (_, i) {
              final c = AppTheme.options[i];
              final on = AppTheme.accent.toARGB32() == c.toARGB32();
              return GestureDetector(
                onTap: () async {
                  await AppTheme.set(c);
                  if (mounted) setState(() {});
                },
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: on ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: on
                          ? Icon(Icons.check,
                              color: c.computeLuminance() > 0.6
                                  ? Colors.black
                                  : Colors.white,
                              size: 28)
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppTheme.names[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: on ? Colors.white : Colors.white60,
                        fontSize: 12,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
