import 'package:flutter/material.dart';

import '../models/kamar.dart';
import '../utils/format_rupiah.dart';
import '../widgets/gambar_kamar.dart';

/// Halaman detail satu unit kamar kost yang menerima objek [Kamar] dari daftar.
class DetailKamarPage extends StatelessWidget {
  const DetailKamarPage({super.key, required this.kamar});

  final Kamar kamar;

  static const _ikonBerdasarkanFasilitas = <String, IconData>{
    'kasur': Icons.bed_outlined,
    'lemari': Icons.door_sliding_outlined,
    'meja belajar': Icons.desk_outlined,
    'kipas angin': Icons.air_outlined,
    'ac': Icons.ac_unit_outlined,
    'kamar mandi dalam': Icons.bathroom_outlined,
  };

  IconData _ikonUntuk(String fasilitas) {
    return _ikonBerdasarkanFasilitas[fasilitas.toLowerCase()] ??
        Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Kamar ${kamar.nomor}')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GambarKamar(
                heroTag: 'foto-kamar-${kamar.id}',
                fotoUrl: kamar.fotoUrl,
                width: double.infinity,
                height: 230,
                borderRadius: 16,
                iconSize: 42,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(kamar.tipe),
                    backgroundColor: warna.secondaryContainer,
                    side: BorderSide.none,
                  ),
                  Chip(
                    label: Text('Kode ${kamar.id}'),
                    side: BorderSide(color: warna.outlineVariant),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('Kamar ${kamar.nomor}', style: teks.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${formatRupiah(kamar.hargaBulanan)} / bulan',
                style: teks.titleMedium?.copyWith(
                  color: warna.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Text('Deskripsi', style: teks.titleMedium),
              const SizedBox(height: 6),
              Text(
                kamar.deskripsi.isNotEmpty
                    ? kamar.deskripsi
                    : 'Belum ada deskripsi untuk kamar ini.',
                style: teks.bodyMedium?.copyWith(color: warna.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Text('Fasilitas', style: teks.titleMedium),
              const SizedBox(height: 10),
              if (kamar.fasilitas.isEmpty)
                Text(
                  'Belum ada daftar fasilitas.',
                  style: teks.bodyMedium?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in kamar.fasilitas)
                      Chip(
                        avatar: Icon(_ikonUntuk(item), size: 18),
                        label: Text(item),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                color: warna.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: warna.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Penghuni',
                              style: teks.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pencatatan penghuni aktif dan pembayaran bulanan akan dihubungkan pada tahap penyimpanan lokal.',
                              style: teks.bodySmall?.copyWith(
                                color: warna.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
