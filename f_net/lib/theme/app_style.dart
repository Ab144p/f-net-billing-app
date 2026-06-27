import 'package:flutter/material.dart';

class AppStyle {
  static const Color bg = Color(0xFF020617);
  static const Color bg2 = Color(0xFF0F172A);
  static const Color card = Color(0xFF071024);
  static const Color field = Color(0xFF0B122A);

  static const Color cyan = Color(0xFF38BDF8);
  static const Color blue = Color(0xFF2563EB);
  static const Color purple = Color(0xFFA855F7);

  static const Color green = Color(0xFF22C55E);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFEF4444);

  static const Color text = Colors.white;
  static const Color muted = Colors.white60;

  static LinearGradient mainGradient = const LinearGradient(
    colors: [
      Color(0xFF38BDF8),
      Color(0xFF2563EB),
      Color(0xFFA855F7),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration pageGradient() {
    return const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.topLeft,
        radius: 1.35,
        colors: [
          Color(0xFF172554),
          Color(0xFF0F172A),
          Color(0xFF020617),
        ],
      ),
    );
  }

  static BoxDecoration cardDecoration({
    Color? borderColor,
    Color? glowColor,
  }) {
    return BoxDecoration(
      color: card.withOpacity(0.94),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.10),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.35),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
        BoxShadow(
          color: (glowColor ?? cyan).withOpacity(0.12),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration softCard({
    Color? color,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: color ?? card.withOpacity(0.92),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.08),
      ),
    );
  }

  static Color statusColor(String status) {
    if (status == 'Tersedia') return green;
    if (status == 'Dipakai') return orange;
    if (status == 'Menunggu') return orange;
    if (status == 'Disetujui') return cyan;
    if (status == 'Selesai') return green;
    return red;
  }

  static Color kategoriColor(String kategori) {
    if (kategori == 'VIP') return purple;
    if (kategori == 'SVIP') return red;
    return cyan;
  }

  static IconData kategoriIcon(String kategori) {
    if (kategori == 'VIP') return Icons.workspace_premium_rounded;
    if (kategori == 'SVIP') return Icons.star_rounded;
    return Icons.desktop_windows_rounded;
  }
}