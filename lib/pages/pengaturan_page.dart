import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/kos_provider.dart';
import '../providers/tema_provider.dart';
import '../services/auth_service.dart';

/// Halaman profil pengelola dan pengaturan aplikasi ([SharedPreferences]).
class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key, this.akun});

  final AkunPengelola? akun;

  /// Menampilkan konfirmasi sebelum keluar akun melalui [AuthService.keluar].
  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Anda perlu masuk kembali menggunakan email dan kata sandi untuk mengelola data kos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    await context.read<AuthService>().keluar();
  }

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
              'Profil',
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
              'Profil Pengelola',
              style: teks.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: warna.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: warna.outlineVariant),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: warna.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_outline,
                          color: warna.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengelola Anvaya Kost',
                              style: teks.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (akun?.email.isNotEmpty ?? false)
                                  ? akun!.email
                                  : 'Anvaya Kost 1005',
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
                          color: warna.tertiaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Aktif',
                          style: teks.labelSmall?.copyWith(
                            color: warna.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: warna.outlineVariant),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _RingkasanKecil(
                        nilai: '${kos.daftarKamar.length}',
                        label: 'Kamar',
                      ),
                      _RingkasanKecil(
                        nilai: '${kos.jumlahKamarTerisi}',
                        label: 'Terisi',
                      ),
                      _RingkasanKecil(
                        nilai: '${kos.daftarPembayaran.length}',
                        label: 'Transaksi',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Pengaturan Tampilan',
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
                      ? 'Tema gelap aktif (tersimpan lokal)'
                      : 'Tema terang aktif (tersimpan lokal)',
                  style: teks.bodySmall?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                ),
                value: temaProvider.isDarkMode,
                onChanged: (nilai) {
                  // Simpan pilihan mode gelap ke SharedPreferences via TemaProvider.
                  context.read<TemaProvider>().ubahTema(nilai);
                },
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Data & Aplikasi',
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
                      '${kos.daftarPenghuni.length} penghuni • '
                      '${kos.daftarPembayaran.length} pembayaran',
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
                  Divider(height: 1, color: warna.outlineVariant),
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/logo_anvaya.png',
                        width: 40,
                        height: 40,
                      ),
                    ),
                    title: Text(
                      'Tentang Aplikasi',
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Anvaya Kost 1005 • Versi 1.0.0',
                      style: teks.bodySmall?.copyWith(
                        color: warna.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              key: const ValueKey('tombol-keluar'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: warna.error,
                side: BorderSide(color: warna.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _konfirmasiKeluar(context),
              icon: const Icon(Icons.logout),
              label: const Text('Keluar Akun'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingkasanKecil extends StatelessWidget {
  const _RingkasanKecil({required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final warna = Theme.of(context).colorScheme;

    return Expanded(
      child: Column(
        children: [
          Text(
            nilai,
            style: teks.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: warna.primary,
            ),
          ),
          Text(
            label,
            style: teks.bodySmall?.copyWith(color: warna.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
