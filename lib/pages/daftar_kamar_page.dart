import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../widgets/gambar_kamar.dart';
import 'detail_kamar_page.dart';

class DaftarKamarPage extends StatefulWidget {
  const DaftarKamarPage({super.key});

  @override
  State<DaftarKamarPage> createState() => _DaftarKamarPageState();
}

class _DaftarKamarPageState extends State<DaftarKamarPage> {
  static const _pilihanFilter = ['Semua', 'Kosong', 'Terisi'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final kos = context.read<KosProvider>();
      if (kos.daftarKamar.isEmpty && !kos.sedangMemuat) {
        kos.muatAwal();
      }
    });
  }

  Future<void> _muatUlang() async {
    await context.read<KosProvider>().muatKamarDariApi();
  }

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
            const Text('Anvaya Kost'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: _bangunIsi(context, tema, kos),
      ),
    );
  }

  Widget _bangunIsi(BuildContext context, ThemeData tema, KosProvider kos) {
    if (kos.sedangMemuat && kos.daftarKamar.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Memuat daftar kamar',
        ),
      );
    }

    if (kos.pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 36),
              const SizedBox(height: 12),
              Text(
                kos.pesanError!,
                textAlign: TextAlign.center,
              ),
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar kamar',
                style: tema.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${kos.daftarKamar.length} kamar • '
                '${kos.jumlahKamarTerisi} terisi, '
                '${kos.jumlahKamarKosong} kosong',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final status in _pilihanFilter)
                    ChoiceChip(
                      label: Text(status),
                      selected: kos.filterStatus == status,
                      onSelected: (_) {
                        context.read<KosProvider>().ubahFilterStatus(status);
                      },
                    ),
                ],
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
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    itemCount: kamarTampil.length,
                    itemBuilder: (context, index) {
                      final kamar = kamarTampil[index];
                      final penghuniAktif = kos.penghuniAktifUntukKamar(
                        kamar.id,
                      );
                      return _KartuKamar(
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

class _KartuKamar extends StatelessWidget {
  const _KartuKamar({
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

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              GambarKamar(
                heroTag: 'foto-kamar-${kamar.id}',
                fotoUrl: kamar.fotoUrl,
                width: 104,
                height: 84,
                borderRadius: 8,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Kamar ${kamar.nomor}',
                            style: tema.textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: terisi
                                ? warna.primaryContainer
                                : warna.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            terisi ? 'Terisi' : 'Kosong',
                            style: tema.textTheme.labelSmall?.copyWith(
                              color: terisi
                                  ? warna.onPrimaryContainer
                                  : warna.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(kamar.tipe, style: tema.textTheme.bodyMedium),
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
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: warna.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: warna.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
