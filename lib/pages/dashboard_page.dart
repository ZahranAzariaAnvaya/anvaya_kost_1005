import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import 'detail_kamar_page.dart';

/// Halaman ringkasan operasional kos: keterisian kamar, pemasukan bulanan,
/// dan daftar penghuni aktif.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.onBukaTabKamar});

  final VoidCallback? onBukaTabKamar;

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

    final bulanIni = formatBulanIso(DateTime.now());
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
            const Text('Dashboard'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<KosProvider>().muatAwal(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('Ringkasan Kos', style: teks.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Periode $bulanIni',
                style: teks.bodyMedium?.copyWith(color: warna.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              if (kos.pesanError != null)
                Card(
                  elevation: 0,
                  color: warna.errorContainer,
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
              _KartuProgresHunian(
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
                      warnaTeks: warna.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuAngka(
                      judul: 'Kamar Kosong',
                      nilai: '$kosong',
                      ikon: Icons.meeting_room_outlined,
                      warnaLatar: warna.secondaryContainer,
                      warnaTeks: warna.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _KartuAngka(
                judul: 'Pemasukan Bulan Ini ($bulanIni)',
                nilai: formatRupiah(pemasukanBulanIni),
                ikon: Icons.payments_outlined,
                warnaLatar: warna.surfaceContainerLow,
                warnaTeks: warna.onSurface,
              ),
              const SizedBox(height: 24),
              Text('Penghuni Aktif', style: teks.titleMedium),
              const SizedBox(height: 8),
              if (penghuniAktif.isEmpty)
                Card(
                  elevation: 0,
                  color: warna.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Belum ada penghuni aktif.',
                          style: teks.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih kamar di tab Kamar untuk mencatat penghuni masuk.',
                          style: teks.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                        if (onBukaTabKamar != null) ...[
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: onBukaTabKamar,
                            child: const Text('Buka Daftar Kamar'),
                          ),
                        ],
                      ],
                    ),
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
                      final dibayar = penghuni.id == null
                          ? 0
                          : kos.totalDibayarPenghuniBulan(
                              penghuni.id!,
                              bulanIni,
                            );
                      final lunas =
                          kamar != null && dibayar >= kamar.hargaBulanan;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        color: warna.surfaceContainerLow,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: warna.primaryContainer,
                            child: Text(
                              kamar?.nomor ?? penghuni.kamarId,
                              style: TextStyle(
                                color: warna.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          title: Text(penghuni.nama),
                          subtitle: Text(
                            kamar == null
                                ? 'Kode ${penghuni.kamarId}'
                                : 'Kamar ${kamar.nomor} • '
                                    '${lunas ? 'Lunas $bulanIni' : 'Belum lunas $bulanIni'}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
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

class _KartuProgresHunian extends StatelessWidget {
  const _KartuProgresHunian({
    required this.terisi,
    required this.totalKamar,
    required this.rasioHunian,
  });

  final int terisi;
  final int totalKamar;
  final double rasioHunian;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final persen = (rasioHunian * 100).round();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warna.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: terisi > 0 ? warna.primary.withValues(alpha: 0.4) : warna.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tingkat Keterisian', style: tema.textTheme.titleSmall),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  '$persen% ($terisi/$totalKamar)',
                  key: ValueKey('$terisi-$totalKamar'),
                  style: tema.textTheme.labelLarge?.copyWith(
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
    required this.warnaTeks,
  });

  final String judul;
  final String nilai;
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaTeks;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warnaTeks, size: 22),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              nilai,
              key: ValueKey(nilai),
              style: teks.titleLarge?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            judul,
            style: teks.bodySmall?.copyWith(color: warnaTeks),
          ),
        ],
      ),
    );
  }
}
