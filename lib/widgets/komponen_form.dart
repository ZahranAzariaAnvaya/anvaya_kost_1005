import 'package:flutter/material.dart';

/// Tombol kembali berbentuk lingkaran lembut yang seragam di halaman turunan.
class TombolKembali extends StatelessWidget {
  const TombolKembali({super.key});

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Center(
        child: IconButton(
          tooltip: 'Kembali',
          style: IconButton.styleFrom(
            backgroundColor: warna.surfaceContainer,
            shape: const CircleBorder(),
          ),
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// Dekorasi standar untuk field input pada form operasional kos.
InputDecoration dekorasiInputForm(
  ThemeData tema, {
  required String hintText,
  required IconData prefixIcon,
  Widget? suffixIcon,
}) {
  final warna = tema.colorScheme;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: warna.outlineVariant),
  );

  return InputDecoration(
    hintText: hintText,
    filled: true,
    fillColor: warna.surface,
    prefixIcon: Icon(prefixIcon, size: 20, color: warna.onSurfaceVariant),
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: warna.primary, width: 1.5),
    ),
  );
}
