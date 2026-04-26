import 'package:flutter/material.dart';

class CosolaColors {
  CosolaColors._();

  // Primario - blu industriale
  static const Color primary = Color(0xFF003366);
  static const Color primaryDark = Color(0xFF001F3F);
  static const Color primaryLight = Color(0xFF335C85);

  // Accento - arancio costruzioni
  static const Color accent = Color(0xFFFF6B00);
  static const Color accentDark = Color(0xFFCC5500);
  static const Color accentLight = Color(0xFFFFAA66);

  // Categorie prodotti (palette colorata)
  static const Color catCaldo = Color(0xFF6F4E37);
  static const Color catFreddo = Color(0xFF1976D2);
  static const Color catSnack = Color(0xFFE65100);
  static const Color catDpi = Color(0xFF388E3C);
  static const Color catUtensili = Color(0xFF7B1FA2);

  // Avatar colors per iniziali
  static const List<Color> avatarPalette = [
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF673AB7),
    Color(0xFF3F51B5),
    Color(0xFF009688),
    Color(0xFFFF5722),
    Color(0xFF795548),
    Color(0xFF607D8B),
  ];

  // Neutri
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE0E4EA);

  // Testi
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnPrimary = Colors.white;

  // Stati
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF003366),
      Color(0xFF1976D2),
      Color(0xFF003366),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient welcomeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFEDF4FF),
      Color(0xFFFFF4ED),
    ],
  );
}
