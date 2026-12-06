import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'intro_vets_screen.dart';
import 'vets_screen.dart';

class VetsEntryScreen extends StatefulWidget {
  const VetsEntryScreen({super.key});

  @override
  State<VetsEntryScreen> createState() => _VetsEntryScreenState();
}

class _VetsEntryScreenState extends State<VetsEntryScreen> {
  bool? seen;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => seen = prefs.getBool('vets_intro_seen') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    if (seen == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return seen!
        ? const VetsScreen()
        : IntroVetsScreen(
            onFinish: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('vets_intro_seen', true);
              if (!mounted) return;
              setState(() => seen = true);
            },
          );
  }
}
