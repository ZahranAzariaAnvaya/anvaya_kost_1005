import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/kos_provider.dart';
import '../providers/tema_provider.dart';

/// Halaman profil pengelola dan pengaturan aplikasi ([SharedPreferences]).
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;

    final temaProvider = context.watch<TemaProvider>();
    final kos = context.watch<KosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo_anvaya.png',
                width: 30,
                height: 30,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Pengaturan',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Profil & Aplikasi',
              style: teks.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: warna.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: warna.outlineVariant),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/logo_anvaya.png',
                      width: 52,
                      height: 52,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Anvaya Kost 1005',
                          style: teks.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pengelola Operasional Kos',
                          style: teks.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: warna.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Pengelola',
                      style: teks.labelSmall?.copyWith(
                        color: warna.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Tampilan',
              style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Material(
              color: warna.surfaceContainerLowest,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: warna.outlineVariant),
              ),
              child: SwitchListTile(
                secondary: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: warna.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      temaProvider.isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      key: ValueKey(temaProvider.isDarkMode),
                      color: warna.primary,
                      size: 20,
                    ),
                  ),
                ),
                title: Text(
                  'Mode Gelap',
                  style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  temaProvider.isDarkMode
                      ? 'Tema gelap aktif (tersimpan di perangkat)'
                      : 'Tema terang aktif (tersimpan di perangkat)',
                  style: teks.bodySmall?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                ),
                value: temaProvider.isDarkMode,
                onChanged: (nilai) {
                  context.read<TemaProvider>().ubahTema(nilai);
                },
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Data Lokal & API',
              style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Material(
              color: warna.surfaceContainerLowest,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: warna.outlineVariant),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: warna.tertiaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.storage_outlined,
                        color: warna.tertiary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Penyimpanan SQLite',
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${kos.daftarPenghuni.length} riwayat penghuni • '
                      '${kos.daftarPembayaran.length} catatan pembayaran',
                      style: teks.bodySmall?.copyWith(
                        color: warna.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: warna.outlineVariant),
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: warna.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.sync_outlined,
                        color: warna.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Muat Ulang Katalog Kamar',
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Ambil ulang 20 kamar dari REST API',
                      style: teks.bodySmall?.copyWith(
                        color: warna.onSurfaceVariant,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: warna.onSurfaceVariant,
                    ),
                    onTap: () async {
                      await context.read<KosProvider>().muatKamarDariApi();
                      if (!context.mounted) return;
                      final error = context.read<KosProvider>().pesanError;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'Katalog kamar berhasil dimuat ulang.',
                          ),
                        ),
                      );
                    },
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
