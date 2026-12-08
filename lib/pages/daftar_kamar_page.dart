import 'package:flutter/material.dart';

import '../models/kamar.dart';
import '../services/kamar_api.dart';
import '../utils/format_rupiah.dart';
import '../widgets/gambar_kamar.dart';
import 'detail_kamar_page.dart';

class DaftarKamarPage extends StatefulWidget {
  const DaftarKamarPage({super.key, required this.kamarApi});

  final KamarApi kamarApi;

  @override
  State<DaftarKamarPage> createState() => _DaftarKamarPageState();
}

class _DaftarKamarPageState extends State<DaftarKamarPage> {
  late Future<List<Kamar>> _daftarKamar;

  @override
  void initState() {
    super.initState();
    _daftarKamar = widget.kamarApi.ambilDaftarKamar();
  }

  Future<void> _muatUlang() async {
    final futureBaru = widget.kamarApi.ambilDaftarKamar();
    setState(() {
      _daftarKamar = futureBaru;
    });
    try {
      await futureBaru;
    } catch (_) {
      // Error tetap ditangani oleh FutureBuilder untuk menampilkan state error + Coba Lagi.
    }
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
        child: FutureBuilder<List<Kamar>>(
          future: _daftarKamar,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Memuat daftar kamar',
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 36),
                      const SizedBox(height: 12),
                      const Text(
                        'Daftar kamar belum bisa dimuat.',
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

            final daftarKamar = snapshot.requireData;
            if (daftarKamar.isEmpty) {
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

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daftar kamar',
                        style: tema.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text('${daftarKamar.length} kamar'),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _muatUlang,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      itemCount: daftarKamar.length,
                      itemBuilder: (context, index) {
                        final kamar = daftarKamar[index];
                        return _KartuKamar(
                          kamar: kamar,
                          onTap: () => _bukaDetail(kamar),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _KartuKamar extends StatelessWidget {
  const _KartuKamar({required this.kamar, required this.onTap});

  final Kamar kamar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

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
                    Text(
                      'Kamar ${kamar.nomor}',
                      style: tema.textTheme.titleMedium,
                    ),
                    Text(kamar.tipe, style: tema.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRupiah(kamar.hargaBulanan)} / bulan',
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: tema.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
