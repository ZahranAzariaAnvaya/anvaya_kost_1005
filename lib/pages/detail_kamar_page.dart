import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/pembayaran.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/gambar_kamar.dart';
import 'form_pembayaran_page.dart';
import 'form_penghuni_page.dart';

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

  Future<bool> _tampilkanDialogKonfirmasi(
    BuildContext context, {
    required String judul,
    required String isi,
    required String labelSetuju,
  }) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(labelSetuju),
          ),
        ],
      ),
    );
    return setuju == true;
  }

  Future<void> _bukaFormPenghuni(BuildContext context) async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FormPenghuniPage(kamar: kamar),
      ),
    );
    if (berhasil == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Penghuni Kamar ${kamar.nomor} berhasil dicatat.'),
        ),
      );
    }
  }

  Future<void> _bukaFormPembayaran(
    BuildContext context,
    Penghuni penghuni,
  ) async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FormPembayaranPage(kamar: kamar, penghuni: penghuni),
      ),
    );
    if (berhasil == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran berhasil dicatat.')),
      );
    }
  }

  Future<void> _konfirmasiCheckout(
    BuildContext context,
    Penghuni penghuni,
  ) async {
    final setuju = await _tampilkanDialogKonfirmasi(
      context,
      judul: 'Check-out Penghuni?',
      isi:
          '${penghuni.nama} akan ditandai keluar dari Kamar ${kamar.nomor} '
          'hari ini. Riwayat pembayarannya tetap disimpan.',
      labelSetuju: 'Ya, Check-out',
    );
    if (!setuju || !context.mounted || penghuni.id == null) return;

    await context.read<KosProvider>().checkoutPenghuni(
      penghuni.id!,
      formatTanggalIso(DateTime.now()),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${penghuni.nama} telah check-out.')),
    );
  }

  Future<void> _konfirmasiHapusRiwayat(
    BuildContext context,
    Penghuni penghuni,
  ) async {
    final setuju = await _tampilkanDialogKonfirmasi(
      context,
      judul: 'Hapus Riwayat Penghuni?',
      isi:
          'Data ${penghuni.nama} dan catatan pembayarannya akan dihapus '
          'permanen dari perangkat.',
      labelSetuju: 'Hapus',
    );
    if (!setuju || !context.mounted || penghuni.id == null) return;
    await context.read<KosProvider>().hapusPenghuni(penghuni.id!);
  }

  Future<bool> _konfirmasiHapusPembayaran(
    BuildContext context,
    Pembayaran pembayaran,
  ) {
    return _tampilkanDialogKonfirmasi(
      context,
      judul: 'Hapus Catatan Pembayaran?',
      isi:
          'Catatan pembayaran bulan ${pembayaran.bulan} sebesar '
          '${formatRupiah(pembayaran.jumlah)} akan dihapus permanen.',
      labelSetuju: 'Hapus',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;

    final kos = context.watch<KosProvider>();
    final penghuniAktif = kos.penghuniAktifUntukKamar(kamar.id);
    final semuaPenghuniKamar = kos.riwayatPenghuniKamar(kamar.id);
    final namaBerdasarkanId = <int, String>{
      for (final p in semuaPenghuniKamar)
        if (p.id != null) p.id!: p.nama,
    };
    final riwayatKeluar = [
      for (final p in semuaPenghuniKamar)
        if (!p.isAktif) p,
    ];
    final riwayatPembayaran = kos.pembayaranUntukKamar(kamar.id);
    final bulanIni = formatBulanIso(DateTime.now());
    final dibayarBulanIni = penghuniAktif?.id == null
        ? 0
        : kos.totalDibayarPenghuniBulan(penghuniAktif!.id!, bulanIni);
    final terisi = penghuniAktif != null;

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
                    label: Text(terisi ? 'Terisi' : 'Kosong'),
                    backgroundColor: terisi
                        ? warna.primaryContainer
                        : warna.secondaryContainer,
                    side: BorderSide.none,
                  ),
                  Chip(
                    label: Text(kamar.tipe),
                    side: BorderSide(color: warna.outlineVariant),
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
              _KartuPenghuniAktif(
                penghuniAktif: penghuniAktif,
                hargaBulanan: kamar.hargaBulanan,
                bulanIni: bulanIni,
                dibayarBulanIni: dibayarBulanIni,
                onTambahPenghuni: () => _bukaFormPenghuni(context),
                onCatatPembayaran: penghuniAktif == null
                    ? null
                    : () => _bukaFormPembayaran(context, penghuniAktif),
                onCheckout: penghuniAktif == null
                    ? null
                    : () => _konfirmasiCheckout(context, penghuniAktif),
              ),
              const SizedBox(height: 24),
              Text('Riwayat Pembayaran', style: teks.titleMedium),
              const SizedBox(height: 6),
              if (riwayatPembayaran.isEmpty)
                Text(
                  'Belum ada catatan pembayaran untuk kamar ini.',
                  style: teks.bodyMedium?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                )
              else ...[
                Text(
                  'Geser ke kiri pada catatan untuk menghapus.',
                  style: teks.bodySmall?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                for (final bayar in riwayatPembayaran)
                  _ItemPembayaran(
                    pembayaran: bayar,
                    namaPenghuni:
                        namaBerdasarkanId[bayar.penghuniId] ?? 'Penghuni',
                    confirmDismiss: () =>
                        _konfirmasiHapusPembayaran(context, bayar),
                    onDismissed: () async {
                      if (bayar.id == null) return;
                      await context.read<KosProvider>().hapusPembayaran(
                        bayar.id!,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Catatan pembayaran dihapus.'),
                        ),
                      );
                    },
                  ),
              ],
              if (riwayatKeluar.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Riwayat Penghuni Sebelumnya', style: teks.titleMedium),
                const SizedBox(height: 8),
                for (final mantan in riwayatKeluar)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    color: warna.surfaceContainerLow,
                    child: ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(mantan.nama),
                      subtitle: Text(
                        '${mantan.tanggalMasuk} s.d. ${mantan.tanggalKeluar}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus riwayat penghuni',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            _konfirmasiHapusRiwayat(context, mantan),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuPenghuniAktif extends StatelessWidget {
  const _KartuPenghuniAktif({
    required this.penghuniAktif,
    required this.hargaBulanan,
    required this.bulanIni,
    required this.dibayarBulanIni,
    required this.onTambahPenghuni,
    required this.onCatatPembayaran,
    required this.onCheckout,
  });

  final Penghuni? penghuniAktif;
  final int hargaBulanan;
  final String bulanIni;
  final int dibayarBulanIni;
  final VoidCallback onTambahPenghuni;
  final VoidCallback? onCatatPembayaran;
  final VoidCallback? onCheckout;

  String _statusBayarBulanIni() {
    if (dibayarBulanIni <= 0) {
      return 'Status $bulanIni: Belum bayar';
    }
    final sisa = hargaBulanan - dibayarBulanIni;
    if (sisa > 0) {
      return 'Status $bulanIni: Cicilan • Kurang ${formatRupiah(sisa)}';
    }
    return 'Status $bulanIni: Lunas';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;
    final penghuni = penghuniAktif;

    return Card(
      elevation: 0,
      color: warna.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  penghuni == null
                      ? Icons.meeting_room_outlined
                      : Icons.person_outline,
                  color: warna.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  penghuni == null ? 'Kamar Kosong' : 'Penghuni Aktif',
                  style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (penghuni == null) ...[
              Text(
                'Kamar ini belum memiliki penghuni aktif dan siap ditempati.',
                style: teks.bodyMedium?.copyWith(color: warna.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onTambahPenghuni,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Catat Penghuni Masuk'),
              ),
            ] else ...[
              Text(penghuni.nama, style: teks.titleSmall),
              const SizedBox(height: 4),
              Text(
                'HP: ${penghuni.noHp}',
                style: teks.bodyMedium?.copyWith(color: warna.onSurfaceVariant),
              ),
              Text(
                'Masuk sejak: ${penghuni.tanggalMasuk}',
                style: teks.bodyMedium?.copyWith(color: warna.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: dibayarBulanIni >= hargaBulanan
                      ? warna.secondaryContainer
                      : warna.tertiaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusBayarBulanIni(),
                  style: teks.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: dibayarBulanIni >= hargaBulanan
                        ? warna.onSecondaryContainer
                        : warna.onTertiaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onCatatPembayaran,
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Catat Pembayaran'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onCheckout,
                icon: const Icon(Icons.logout_outlined),
                label: const Text('Check-out Penghuni'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemPembayaran extends StatelessWidget {
  const _ItemPembayaran({
    required this.pembayaran,
    required this.namaPenghuni,
    required this.confirmDismiss,
    required this.onDismissed,
  });

  final Pembayaran pembayaran;
  final String namaPenghuni;
  final Future<bool> Function() confirmDismiss;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final catatanTeks = pembayaran.catatan.isNotEmpty
        ? ' • ${pembayaran.catatan}'
        : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('bayar-${pembayaran.id}-${pembayaran.tanggalBayar}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => confirmDismiss(),
        onDismissed: (_) => onDismissed(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: warna.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.delete_outline, color: warna.onErrorContainer),
        ),
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: warna.surfaceContainerLow,
          child: ListTile(
            leading: Icon(Icons.receipt_long_outlined, color: warna.primary),
            title: Text(
              formatRupiah(pembayaran.jumlah),
              style: tema.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Bulan ${pembayaran.bulan} • $namaPenghuni\n'
              'Bayar: ${pembayaran.tanggalBayar}$catatanTeks',
            ),
            isThreeLine: true,
          ),
        ),
      ),
    );
  }
}
