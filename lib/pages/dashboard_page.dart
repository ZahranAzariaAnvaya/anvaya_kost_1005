import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import 'detail_kamar_page.dart';

/// Halaman ringkasan operasional kos: keterisian kamar, pemasukan per periode,
/// dan daftar penghuni aktif.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.onBukaTabKamar});

  final VoidCallback? onBukaTabKamar;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late DateTime _bulanDipilih;

  @override
  void initState() {
    super.initState();
    final sekarang = DateTime.now();
    _bulanDipilih = DateTime(sekarang.year, sekarang.month);
  }

  /// Mengubah bulan periode yang ditampilkan pada ringkasan pemasukan & status.
  void _geserBulan(int selisih) {
    setState(() {
      _bulanDipilih = DateTime(
        _bulanDipilih.year,
        _bulanDipilih.month + selisih,
      );
    });
  }

  Kamar? _cariKamar(List<Kamar> daftar, String kamarId) {
    for (final kamar in daftar) {
      if (kamar.id == kamarId) return kamar;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;
    final kos = context.watch<KosProvider>();

    // Hitung metrik ringkasan berdasarkan periode terpilih dan data aktif dari Provider.
    final bulanIni = formatBulanIso(_bulanDipilih);
    final totalKamar = kos.daftarKamar.length;
    final terisi = kos.jumlahKamarTerisi;
    final kosong = kos.jumlahKamarKosong;
    final pemasukanBulanIni = kos.totalPemasukanUntukBulan(bulanIni);
    final rasioHunian = totalKamar == 0 ? 0.0 : terisi / totalKamar;
    final penghuniAktif = [
      for (final p in kos.daftarPenghuni)
        if (p.isAktif) p,
    ];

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
              'Dashboard',
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<KosProvider>().muatAwal(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ringkasan Kos',
                          style: teks.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Periode $bulanIni',
                          style: teks.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PemilihPeriode(
                    periode: bulanIni,
                    onSebelumnya: () => _geserBulan(-1),
                    onBerikutnya: () => _geserBulan(1),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (kos.pesanError != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: warna.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.cloud_off_outlined,
                      color: warna.onErrorContainer,
                    ),
                    title: Text(
                      kos.pesanError!,
                      style: TextStyle(color: warna.onErrorContainer),
                    ),
                    trailing: TextButton(
                      onPressed: () =>
                          context.read<KosProvider>().muatKamarDariApi(),
                      child: const Text('Coba Lagi'),
                    ),
                  ),
                ),
              _KartuRingkasanUtama(
                bulanIni: bulanIni,
                nominalPemasukan: formatRupiah(pemasukanBulanIni),
                terisi: terisi,
                totalKamar: totalKamar,
                rasioHunian: rasioHunian,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KartuAngka(
                      judul: 'Kamar Terisi',
                      nilai: '$terisi',
                      ikon: Icons.person_outline,
                      warnaLatar: warna.primaryContainer,
                      warnaBorder: warna.primary.withValues(alpha: 0.16),
                      warnaIkonLatar: warna.surfaceContainerLowest,
                      warnaIkon: warna.primary,
                      warnaTitik: warna.primary,
                      warnaTeks: warna.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuAngka(
                      judul: 'Kamar Kosong',
                      nilai: '$kosong',
                      ikon: Icons.meeting_room_outlined,
                      warnaLatar: warna.surfaceContainerLowest,
                      warnaBorder: warna.outlineVariant,
                      warnaIkonLatar: warna.surfaceContainer,
                      warnaIkon: warna.onSurfaceVariant,
                      warnaTitik: warna.primary,
                      warnaTeks: warna.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Penghuni Aktif',
                style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              if (penghuniAktif.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: warna.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: warna.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum ada penghuni aktif.', style: teks.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih kamar di tab Kamar untuk mencatat penghuni masuk.',
                        style: teks.bodySmall?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      if (widget.onBukaTabKamar != null) ...[
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: widget.onBukaTabKamar,
                          child: const Text('Buka Daftar Kamar'),
                        ),
                      ],
                    ],
                  ),
                )
              else
                for (final penghuni in penghuniAktif) ...[
                  Builder(
                    builder: (context) {
                      final kamar = _cariKamar(
                        kos.daftarKamar,
                        penghuni.kamarId,
                      );
                      final belumLunas = kamar == null
                          ? const <String>[]
                          : kos.bulanBelumLunas(kamar, penghuni, bulanIni);
                      final bulanMasuk = bulanDariTanggalIso(
                        penghuni.tanggalMasuk,
                      );
                      final sebelumMasuk = bulanIni.compareTo(bulanMasuk) < 0;
                      final statusRingkas = kamar == null
                          ? 'Kode ${penghuni.kamarId}'
                          : sebelumMasuk
                          ? 'Kamar ${kamar.nomor} • Masuk ${penghuni.tanggalMasuk}'
                          : belumLunas.isEmpty
                          ? 'Kamar ${kamar.nomor} • Lunas s.d. $bulanIni'
                          : 'Kamar ${kamar.nomor} • Belum lunas ${belumLunas.length} bln';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: warna.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: warna.outlineVariant),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: warna.primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                kamar?.nomor ?? penghuni.kamarId,
                                style: teks.labelLarge?.copyWith(
                                  color: warna.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            title: Text(
                              penghuni.nama,
                              style: teks.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              statusRingkas,
                              style: teks.bodySmall?.copyWith(
                                color: warna.onSurfaceVariant,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: warna.onSurfaceVariant,
                            ),
                            onTap: kamar == null
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            DetailKamarPage(kamar: kamar),
                                      ),
                                    );
                                  },
                          ),
                        ),
                      );
                    },
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuRingkasanUtama extends StatelessWidget {
  const _KartuRingkasanUtama({
    required this.bulanIni,
    required this.nominalPemasukan,
    required this.terisi,
    required this.totalKamar,
    required this.rasioHunian,
  });

  final String bulanIni;
  final String nominalPemasukan;
  final int terisi;
  final int totalKamar;
  final double rasioHunian;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;
    final persen = (rasioHunian * 100).round();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: terisi > 0
              ? warna.primary.withValues(alpha: 0.25)
              : warna.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pemasukan Bulan Ini ($bulanIni)',
                      style: teks.bodySmall?.copyWith(
                        color: warna.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        nominalPemasukan,
                        key: ValueKey(nominalPemasukan),
                        style: teks.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: warna.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.payments_outlined,
                  color: warna.primary,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: warna.outlineVariant),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tingkat Keterisian',
                style: teks.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  '$persen% ($terisi/$totalKamar)',
                  key: ValueKey('$terisi-$totalKamar'),
                  style: teks.labelLarge?.copyWith(
                    color: warna.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rasioHunian,
              minHeight: 8,
              backgroundColor: warna.surfaceContainer,
              color: warna.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  const _KartuAngka({
    required this.judul,
    required this.nilai,
    required this.ikon,
    required this.warnaLatar,
    required this.warnaIkonLatar,
    required this.warnaIkon,
    required this.warnaTitik,
    required this.warnaTeks,
    this.warnaBorder,
  });

  final String judul;
  final String nilai;
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaIkonLatar;
  final Color warnaIkon;
  final Color warnaTitik;
  final Color warnaTeks;
  final Color? warnaBorder;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(16),
        border: warnaBorder != null ? Border.all(color: warnaBorder!) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: warnaIkonLatar,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ikon, color: warnaIkon, size: 18),
              ),
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: warnaTitik,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              nilai,
              key: ValueKey(nilai),
              style: teks.headlineMedium?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            judul,
            style: teks.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PemilihPeriode extends StatelessWidget {
  const _PemilihPeriode({
    required this.periode,
    required this.onSebelumnya,
    required this.onBerikutnya,
  });

  final String periode;
  final VoidCallback onSebelumnya;
  final VoidCallback onBerikutnya;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left, size: 20),
            onPressed: onSebelumnya,
          ),
          Text(
            periode,
            style: tema.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right, size: 20),
            onPressed: onBerikutnya,
          ),
        ],
      ),
    );
  }
}
