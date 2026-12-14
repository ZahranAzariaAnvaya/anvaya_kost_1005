import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../widgets/gambar_kamar.dart';
import 'detail_kamar_page.dart';

/// Halaman utama daftar 20 kamar dengan mode tampilan List/Grid serta filter status.
class DaftarKamarPage extends StatefulWidget {
  const DaftarKamarPage({super.key});

  @override
  State<DaftarKamarPage> createState() => _DaftarKamarPageState();
}

class _DaftarKamarPageState extends State<DaftarKamarPage> {
  static const _pilihanFilter = ['Semua', 'Kosong', 'Terisi'];
  bool _tampilanGrid = false;

  @override
  void initState() {
    super.initState();
    // Ambil data awal API + SQLite sekali setelah halaman pertama kali tampil.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final kos = context.read<KosProvider>();
      if (kos.daftarKamar.isEmpty && !kos.sedangMemuat) {
        kos.muatAwal();
      }
    });
  }

  /// Memuat ulang katalog kamar dari REST API (dipakai tombol Coba Lagi & tarik ke bawah).
  Future<void> _muatUlang() async {
    await context.read<KosProvider>().muatKamarDariApi();
  }

  /// Membuka [DetailKamarPage] sambil mengirimkan objek [kamar] melalui constructor.
  void _bukaDetail(Kamar kamar) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailKamarPage(kamar: kamar),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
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
              'Anvaya Kost',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: _tampilanGrid ? 'Tampilan List' : 'Tampilan Grid',
              style: IconButton.styleFrom(
                backgroundColor: warna.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                setState(() {
                  _tampilanGrid = !_tampilanGrid;
                });
              },
              icon: Icon(
                _tampilanGrid
                    ? Icons.view_list_rounded
                    : Icons.grid_view_rounded,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _bangunIsi(context, tema, kos),
      ),
    );
  }

  /// Menangani 4 kondisi data REST API: loading, error, kosong, dan data tampil.
  Widget _bangunIsi(BuildContext context, ThemeData tema, KosProvider kos) {
    final warna = tema.colorScheme;

    // 1. Kondisi sedang memuat awal.
    if (kos.sedangMemuat && kos.daftarKamar.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Memuat daftar kamar',
        ),
      );
    }

    // 2. Kondisi gagal memuat API dengan tombol Coba Lagi.
    if (kos.pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 36),
              const SizedBox(height: 12),
              Text(kos.pesanError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _muatUlang,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Kondisi data API berhasil dimuat namun daftar kosong.
    if (kos.daftarKamar.isEmpty) {
      return RefreshIndicator(
        onRefresh: _muatUlang,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 220),
            Center(child: Text('Belum ada data kamar.')),
          ],
        ),
      );
    }

    final kamarTampil = kos.kamarTerfilter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar kamar',
                style: tema.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${kos.daftarKamar.length} kamar • '
                '${kos.jumlahKamarTerisi} terisi, '
                '${kos.jumlahKamarKosong} kosong',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: warna.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('filter-status'),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: warna.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    for (final status in _pilihanFilter)
                      Expanded(
                        child: _TabFilter(
                          label: status,
                          terpilih: kos.filterStatus == status,
                          onTap: () {
                            context.read<KosProvider>().ubahFilterStatus(
                              status,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _muatUlang,
            child: kamarTampil.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 140),
                      Center(
                        child: Text(
                          'Tidak ada kamar dengan status "${kos.filterStatus}".',
                        ),
                      ),
                    ],
                  )
                // 4. Tampilan data: bisa berganti antara GridView.builder dan ListView.builder.
                : _tampilanGrid
                ? GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 216,
                        ),
                    itemCount: kamarTampil.length,
                    itemBuilder: (context, index) {
                      final kamar = kamarTampil[index];
                      final penghuniAktif = kos.penghuniAktifUntukKamar(
                        kamar.id,
                      );
                      return _KartuKamarGrid(
                        kamar: kamar,
                        penghuniAktif: penghuniAktif,
                        onTap: () => _bukaDetail(kamar),
                      );
                    },
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
                    itemCount: kamarTampil.length,
                    itemBuilder: (context, index) {
                      final kamar = kamarTampil[index];
                      final penghuniAktif = kos.penghuniAktifUntukKamar(
                        kamar.id,
                      );
                      return _KartuKamarList(
                        kamar: kamar,
                        penghuniAktif: penghuniAktif,
                        onTap: () => _bukaDetail(kamar),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _TabFilter extends StatelessWidget {
  const _TabFilter({
    required this.label,
    required this.terpilih,
    required this.onTap,
  });

  final String label;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: terpilih ? warna.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: terpilih ? Border.all(color: warna.outlineVariant) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: tema.textTheme.labelMedium?.copyWith(
            fontWeight: terpilih ? FontWeight.w600 : FontWeight.w500,
            color: terpilih ? warna.onSurface : warna.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _BadgeStatusKamar extends StatelessWidget {
  const _BadgeStatusKamar({required this.terisi});

  final bool terisi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final warnaLatar = terisi
        ? warna.primaryContainer
        : warna.tertiaryContainer;
    final warnaIsi = terisi ? warna.primary : warna.tertiary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: warnaIsi, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            terisi ? 'Terisi' : 'Kosong',
            style: tema.textTheme.labelSmall?.copyWith(
              color: warnaIsi,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuKamarList extends StatelessWidget {
  const _KartuKamarList({
    required this.kamar,
    required this.penghuniAktif,
    required this.onTap,
  });

  final Kamar kamar;
  final Penghuni? penghuniAktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final terisi = penghuniAktif != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                GambarKamar(
                  heroTag: 'foto-kamar-${kamar.id}',
                  fotoUrl: kamar.fotoUrl,
                  width: 96,
                  height: 76,
                  borderRadius: 10,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kamar ${kamar.nomor}',
                              style: tema.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _BadgeStatusKamar(terisi: terisi),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        kamar.tipe,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      if (penghuniAktif != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Penghuni: ${penghuniAktif!.nama}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        '${formatRupiah(kamar.hargaBulanan)} / bulan',
                        style: tema.textTheme.labelMedium?.copyWith(
                          color: warna.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: warna.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KartuKamarGrid extends StatelessWidget {
  const _KartuKamarGrid({
    required this.kamar,
    required this.penghuniAktif,
    required this.onTap,
  });

  final Kamar kamar;
  final Penghuni? penghuniAktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final terisi = penghuniAktif != null;

    return Container(
      decoration: BoxDecoration(
        color: warna.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    GambarKamar(
                      heroTag: 'foto-kamar-${kamar.id}',
                      fotoUrl: kamar.fotoUrl,
                      width: double.infinity,
                      height: 108,
                      borderRadius: 10,
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _BadgeStatusKamar(terisi: terisi),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Kamar ${kamar.nomor}',
                  style: tema.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  kamar.tipe,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: warna.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (penghuniAktif != null)
                  Text(
                    penghuniAktif!.nama,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: warna.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const Spacer(),
                Text(
                  '${formatRupiah(kamar.hargaBulanan)} / bln',
                  style: tema.textTheme.labelMedium?.copyWith(
                    color: warna.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
