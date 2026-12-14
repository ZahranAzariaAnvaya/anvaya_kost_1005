import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/pembayaran.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/gambar_kamar.dart';
import '../widgets/komponen_form.dart';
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
    // Hitung tunggakan berurutan sejak bulan masuk penghuni hingga bulan berjalan.
    final riwayatPembayaran = kos.pembayaranUntukKamar(kamar.id);
    final bulanIni = formatBulanIso(DateTime.now());
    final dibayarBulanIni = penghuniAktif?.id == null
        ? 0
        : kos.totalDibayarPenghuniBulan(penghuniAktif!.id!, bulanIni);
    final tunggakanBulan = penghuniAktif == null
        ? const <String>[]
        : kos.bulanBelumLunas(kamar, penghuniAktif, bulanIni);
    final totalTunggakan = penghuniAktif == null
        ? 0
        : kos.totalTunggakanSampai(kamar, penghuniAktif, bulanIni);
    final terisi = penghuniAktif != null;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const TombolKembali(),
        title: Text(
          'Detail Kamar',
          style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _BadgeTitik(
              label: terisi ? 'Terisi' : 'Kosong',
              hijau: !terisi,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GambarKamar(
                heroTag: 'foto-kamar-${kamar.id}',
                fotoUrl: kamar.fotoUrl,
                width: double.infinity,
                height: 220,
                borderRadius: 16,
                iconSize: 42,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _BadgeTitik(
                    label: terisi ? 'Terisi' : 'Kosong',
                    hijau: !terisi,
                  ),
                  _ChipInfo(label: kamar.tipe),
                  _ChipInfo(label: 'Kode ${kamar.id}'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kamar ${kamar.nomor}',
                          style: teks.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tipe ${kamar.tipe}',
                          style: teks.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupiah(kamar.hargaBulanan),
                        style: teks.titleMedium?.copyWith(
                          color: warna.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '/ bulan',
                        style: teks.bodySmall?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Fasilitas',
                style: teks.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: warna.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: warna.outlineVariant),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _ikonUntuk(item),
                              size: 16,
                              color: warna.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(item, style: teks.labelMedium),
                          ],
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              _KartuPenghuniAktif(
                nomorKamar: kamar.nomor,
                penghuniAktif: penghuniAktif,
                hargaBulanan: kamar.hargaBulanan,
                bulanIni: bulanIni,
                dibayarBulanIni: dibayarBulanIni,
                tunggakanBulan: tunggakanBulan,
                totalTunggakan: totalTunggakan,
                onTambahPenghuni: () => _bukaFormPenghuni(context),
                onCatatPembayaran: penghuniAktif == null
                    ? null
                    : () => _bukaFormPembayaran(context, penghuniAktif),
                onCheckout: penghuniAktif == null
                    ? null
                    : () => _konfirmasiCheckout(context, penghuniAktif),
              ),
              const SizedBox(height: 24),
              Text(
                'Riwayat Pembayaran',
                style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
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
                Text(
                  'Riwayat Penghuni Sebelumnya',
                  style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                for (final mantan in riwayatKeluar)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: warna.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: warna.outlineVariant),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: warna.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.history,
                          size: 20,
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      title: Text(
                        mantan.nama,
                        style: teks.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${mantan.tanggalMasuk} s.d. ${mantan.tanggalKeluar}',
                        style: teks.bodySmall?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus riwayat penghuni',
                        icon: Icon(
                          Icons.delete_outline,
                          color: warna.onSurfaceVariant,
                        ),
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

class _BadgeTitik extends StatelessWidget {
  const _BadgeTitik({required this.label, required this.hijau});

  final String label;
  final bool hijau;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final latar = hijau ? warna.tertiaryContainer : warna.primaryContainer;
    final isi = hijau ? warna.tertiary : warna.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: isi, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: tema.textTheme.labelSmall?.copyWith(
              color: isi,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  const _ChipInfo({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.outlineVariant),
      ),
      child: Text(
        label,
        style: tema.textTheme.labelSmall?.copyWith(
          color: warna.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _KartuPenghuniAktif extends StatelessWidget {
  const _KartuPenghuniAktif({
    required this.nomorKamar,
    required this.penghuniAktif,
    required this.hargaBulanan,
    required this.bulanIni,
    required this.dibayarBulanIni,
    required this.tunggakanBulan,
    required this.totalTunggakan,
    required this.onTambahPenghuni,
    required this.onCatatPembayaran,
    required this.onCheckout,
  });

  final String nomorKamar;
  final Penghuni? penghuniAktif;
  final int hargaBulanan;
  final String bulanIni;
  final int dibayarBulanIni;
  final List<String> tunggakanBulan;
  final int totalTunggakan;
  final VoidCallback onTambahPenghuni;
  final VoidCallback? onCatatPembayaran;
  final VoidCallback? onCheckout;

  /// Menyusun teks status bayar: Lunas s.d. bulan ini, cicilan bulan ini, atau jumlah tunggakan.
  String _teksBadgeBayar() {
    if (tunggakanBulan.isEmpty) return 'Lunas s.d. $bulanIni';
    if (tunggakanBulan.length == 1 && tunggakanBulan.first == bulanIni) {
      if (dibayarBulanIni <= 0) return 'Belum bayar $bulanIni';
      return 'Cicilan • Kurang ${formatRupiah(totalTunggakan)}';
    }
    return 'Nunggak ${tunggakanBulan.length} bln '
        '(${formatRupiah(totalTunggakan)})';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;
    final penghuni = penghuniAktif;
    final lunas = tunggakanBulan.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Status Penghuni',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (penghuni != null) ...[
              const SizedBox(width: 8),
              Flexible(
                child: _BadgeTitik(label: _teksBadgeBayar(), hijau: lunas),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: warna.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: warna.outlineVariant),
          ),
          child: penghuni == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: warna.tertiaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.meeting_room_outlined,
                            color: warna.tertiary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kamar Kosong',
                                style: teks.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Kamar siap ditempati penghuni baru.',
                                style: teks.bodySmall?.copyWith(
                                  color: warna.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onTambahPenghuni,
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('Catat Penghuni Masuk'),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: warna.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            nomorKamar,
                            style: teks.labelLarge?.copyWith(
                              color: warna.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                penghuni.nama,
                                style: teks.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Penghuni Aktif',
                                style: teks.bodySmall?.copyWith(
                                  color: warna.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: warna.outlineVariant),
                    const SizedBox(height: 12),
                    _BarisDetail(label: 'Nomor Telepon', nilai: penghuni.noHp),
                    const SizedBox(height: 6),
                    _BarisDetail(
                      label: 'Mulai Sewa',
                      nilai: penghuni.tanggalMasuk,
                    ),
                    const SizedBox(height: 6),
                    _BarisDetail(label: 'Periode Tagihan', nilai: bulanIni),
                    const SizedBox(height: 6),
                    _BarisDetail(
                      label: 'Dibayar ($bulanIni)',
                      nilai: formatRupiah(dibayarBulanIni),
                    ),
                    if (tunggakanBulan.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _BarisDetail(
                        label: 'Belum Lunas',
                        nilai: tunggakanBulan.join(', '),
                      ),
                    ],
                  ],
                ),
        ),
        if (penghuni != null) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onCatatPembayaran,
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Catat Pembayaran'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              side: BorderSide(color: warna.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onCheckout,
            icon: const Icon(Icons.logout_outlined),
            label: const Text('Check-out Penghuni'),
          ),
        ],
      ],
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final warna = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: teks.bodySmall?.copyWith(color: warna.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            nilai,
            textAlign: TextAlign.end,
            style: teks.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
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
    final teks = tema.textTheme;
    final warna = tema.colorScheme;
    final catatanTeks = pembayaran.catatan.isNotEmpty
        ? ' • ${pembayaran.catatan}'
        : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      // Gesture geser ke kiri (swipe-to-delete) untuk menghapus riwayat pembayaran.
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
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.delete_outline, color: warna.onErrorContainer),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: warna.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: warna.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: warna.tertiaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: warna.tertiary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periode ${pembayaran.bulan}',
                      style: teks.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$namaPenghuni • ${pembayaran.tanggalBayar}$catatanTeks',
                      style: teks.bodySmall?.copyWith(
                        color: warna.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(pembayaran.jumlah),
                style: teks.titleSmall?.copyWith(
                  color: warna.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
