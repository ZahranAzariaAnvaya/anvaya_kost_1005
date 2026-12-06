import 'package:flutter/material.dart';

import '../models/kamar.dart';
import '../services/kamar_api.dart';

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

  void _muatUlang() {
    setState(() {
      _daftarKamar = widget.kamarApi.ambilDaftarKamar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Anvaya Kost')),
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
              return const Center(child: Text('Belum ada data kamar.'));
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
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    itemCount: daftarKamar.length,
                    itemBuilder: (context, index) {
                      return _KartuKamar(kamar: daftarKamar[index]);
                    },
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
  const _KartuKamar({required this.kamar});

  final Kamar kamar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final harga = kamar.hargaBulanan.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}.',
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 104,
                height: 84,
                child: ColoredBox(
                  color: tema.colorScheme.surfaceContainerHighest,
                  child: Image.network(
                    kamar.fotoUrl,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    loadingBuilder: (context, gambar, progres) {
                      if (progres == null) return gambar;
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.bed_outlined);
                    },
                  ),
                ),
              ),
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
                    'Rp$harga / bulan',
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: tema.colorScheme.primary,
                    ),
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
