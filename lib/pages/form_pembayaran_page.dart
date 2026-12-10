import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';

/// Formulir untuk mencatat pembayaran sewa bulanan bagi [penghuni] di [kamar].
class FormPembayaranPage extends StatefulWidget {
  const FormPembayaranPage({
    super.key,
    required this.kamar,
    required this.penghuni,
  });

  final Kamar kamar;
  final Penghuni penghuni;

  @override
  State<FormPembayaranPage> createState() => _FormPembayaranPageState();
}

class _FormPembayaranPageState extends State<FormPembayaranPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bulanController;
  late final TextEditingController _jumlahController;
  final _biayaTambahanController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime _tanggalBayar = DateTime.now();
  bool _sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();
    final bulanAwal = formatBulanIso(DateTime.now());
    final sisa = context.read<KosProvider>().sisaTagihanBulan(
      widget.kamar,
      widget.penghuni,
      bulanAwal,
    );
    _bulanController = TextEditingController(text: bulanAwal);
    _jumlahController = TextEditingController(
      text: (sisa > 0 ? sisa : widget.kamar.hargaBulanan).toString(),
    );
  }

  @override
  void dispose() {
    _bulanController.dispose();
    _jumlahController.dispose();
    _biayaTambahanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  String _gabungCatatan(int tambahan, String catatanAsli) {
    final isi = catatanAsli.trim();
    if (tambahan <= 0) return isi;
    final teksTambahan = 'Tambahan ${formatRupiah(tambahan)}';
    if (isi.isEmpty) return teksTambahan;
    return '$teksTambahan ($isi)';
  }

  Future<void> _pilihTanggalBayar() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggalBayar,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (dipilih != null) {
      setState(() {
        _tanggalBayar = dipilih;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final penghuniId = widget.penghuni.id;
    if (penghuniId == null) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final pokok = int.parse(_jumlahController.text.trim());
      final tambahan = int.tryParse(_biayaTambahanController.text.trim()) ?? 0;
      await context.read<KosProvider>().tambahPembayaran(
        penghuniId: penghuniId,
        bulan: _bulanController.text.trim(),
        jumlah: pokok + tambahan,
        tanggalBayar: formatTanggalIso(_tanggalBayar),
        catatan: _gabungCatatan(tambahan, _catatanController.text),
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _sedangMenyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kos = context.watch<KosProvider>();
    final periode = _bulanController.text.trim();
    final sisaBulanDipilih = kos.sisaTagihanBulan(
      widget.kamar,
      widget.penghuni,
      periode,
    );
    final pokokSaatIni = int.tryParse(_jumlahController.text.trim()) ?? 0;
    final tambahanSaatIni =
        int.tryParse(_biayaTambahanController.text.trim()) ?? 0;
    final totalSaatIni = pokokSaatIni + tambahanSaatIni;

    return Scaffold(
      appBar: AppBar(title: Text('Pembayaran Kamar ${widget.kamar.nomor}')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Penghuni: ${widget.penghuni.nama}',
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Kamar ${widget.kamar.nomor} • '
                  '${formatRupiah(widget.kamar.hargaBulanan)} / bulan',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    sisaBulanDipilih == 0
                        ? 'Sewa pokok bulan $periode sudah lunas.'
                        : 'Sisa sewa pokok bulan $periode: '
                              '${formatRupiah(sisaBulanDipilih)}',
                    style: tema.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _bulanController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Periode Bulan',
                    hintText: 'Contoh: 2026-12',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.date_range_outlined),
                  ),
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Periode bulan wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nominal Sewa / Cicilan (Rp)',
                    hintText: 'Contoh: 650000',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (nilai) {
                    final angka = int.tryParse((nilai ?? '').trim());
                    if (angka == null || angka <= 0) {
                      return 'Nominal pembayaran harus lebih dari 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _biayaTambahanController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Biaya Tambahan (Opsional, Rp)',
                    hintText: 'Contoh: 50000 (listrik/parkir)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.add_card_outlined),
                  ),
                  validator: (nilai) {
                    final teks = (nilai ?? '').trim();
                    if (teks.isEmpty) return null;
                    final angka = int.tryParse(teks);
                    if (angka == null || angka < 0) {
                      return 'Biaya tambahan harus berupa angka.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pilihTanggalBayar,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Bayar',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatTanggalIso(_tanggalBayar)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatanController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (Opsional)',
                    hintText: 'Contoh: Transfer BCA / Listrik',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Total dicatat: ${formatRupiah(totalSaatIni)}',
                  style: tema.textTheme.titleSmall?.copyWith(
                    color: tema.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _sedangMenyimpan ? null : _simpan,
                  icon: _sedangMenyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _sedangMenyimpan ? 'Menyimpan...' : 'Simpan Pembayaran',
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
