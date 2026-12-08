import 'package:flutter/material.dart';

/// Menampilkan foto kamar dari jaringan dengan animasi [Hero], indikator muat,
/// dan tampilan cadangan saat gambar gagal dimuat.
class GambarKamar extends StatelessWidget {
  const GambarKamar({
    super.key,
    required this.heroTag,
    required this.fotoUrl,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.iconSize = 24,
  });

  final String heroTag;
  final String fotoUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Hero(
      tag: heroTag,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: ColoredBox(
            color: tema.colorScheme.surfaceContainerHighest,
            child: Image.network(
              fotoUrl,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              loadingBuilder: (context, gambar, progres) {
                if (progres == null) return gambar;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Icon(Icons.bed_outlined, size: iconSize),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
