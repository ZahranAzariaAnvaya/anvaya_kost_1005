import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../utils/format_tanggal.dart';
import '../widgets/komponen_form.dart';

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
    final kos = context.read<KosProvider>();
    final bulanSekarang = formatBulanIso(DateTime.now());
    // Arahkan default periode ke bulan tertunggak paling awal beserta sisa tagihannya.
    final belumLunas = kos.bulanBelumLunas(
      widget.kamar,
      widget.penghuni,
      bulanSekarang,
    );
    final bulanAwal = belumLunas.isNotEmpty ? belumLunas.first : bulanSekarang;
    final sisa = kos.sisaTagihanBulan(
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

  /// Memvalidasi input lalu menyimpan pembayaran (pokok + biaya tambahan) ke SQLite.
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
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
    final teks = tema.textTheme;
    final warna = tema.colorScheme;

    final kos = context.watch<KosProvider>();
    final bulanSekarang = formatBulanIso(DateTime.now());
    final daftarTunggakan = kos.bulanBelumLunas(
      widget.kamar,
      widget.penghuni,
      bulanSekarang,
    );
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
    final lunas = sisaBulanDipilih == 0;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: const TombolKembali(),
        title: Text(
          'Pembayaran Kamar ${widget.kamar.nomor}',
          style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: warna.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: warna.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: lunas
                              ? warna.tertiaryContainer
                              : warna.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.payments_outlined,
                          color: lunas ? warna.tertiary : warna.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.penghuni.nama,
                              style: teks.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              lunas
                                  ? 'Sewa pokok bulan $periode sudah lunas'
                                  : 'Sisa sewa $periode: '
                                      '${formatRupiah(sisaBulanDipilih)}',
                              style: teks.bodySmall?.copyWith(
                                color: lunas
                                    ? warna.tertiary
                                    : warna.onSurfaceVariant,
                              ),
                            ),
                            if (daftarTunggakan.length > 1) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Belum lunas: ${daftarTunggakan.join(', ')}',
                                style: teks.bodySmall?.copyWith(
                                  color: warna.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: warna.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: warna.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Periode Bulan',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-bulan-bayar'),
                        controller: _bulanController,
                        onChanged: (_) => setState(() {}),
                        decoration: dekorasiInputForm(
                          tema,
                          hintText: 'Contoh: 2026-12',
                          prefixIcon: Icons.date_range_outlined,
                        ),
                        validator: (nilai) {
                          // Pastikan periode berformat YYYY-MM dan tidak lebih awal dari bulan masuk.
                          final teksBulan = (nilai ?? '').trim();
                          if (teksBulan.isEmpty) {
                            return 'Periode bulan wajib diisi.';
                          }
                          final tanggalPeriode = parseBulanIso(teksBulan);
                          if (tanggalPeriode == null) {
                            return 'Gunakan format YYYY-MM, contoh 2026-12.';
                          }
                          final bulanMasuk = bulanDariTanggalIso(
                            widget.penghuni.tanggalMasuk,
                          );
                          final tanggalMasuk = parseBulanIso(bulanMasuk);
                          if (tanggalMasuk != null &&
                              tanggalPeriode.isBefore(tanggalMasuk)) {
                            return 'Periode tidak boleh sebelum bulan masuk ($bulanMasuk).';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nominal Sewa / Cicilan (Rp)',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-nominal-bayar'),
                        controller: _jumlahController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: dekorasiInputForm(
                          tema,
                          hintText: 'Contoh: 650000',
                          prefixIcon: Icons.payments_outlined,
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
                      Text(
                        'Biaya Tambahan (Opsional, Rp)',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-biaya-tambahan'),
                        controller: _biayaTambahanController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: dekorasiInputForm(
                          tema,
                          hintText: 'Contoh: 50000 (listrik/parkir)',
                          prefixIcon: Icons.add_card_outlined,
                        ),
                        validator: (nilai) {
                          final isi = (nilai ?? '').trim();
                          if (isi.isEmpty) return null;
                          final angka = int.tryParse(isi);
                          if (angka == null || angka < 0) {
                            return 'Biaya tambahan harus berupa angka.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tanggal Bayar',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pilihTanggalBayar,
                        borderRadius: BorderRadius.circular(10),
                        child: InputDecorator(
                          decoration: dekorasiInputForm(
                            tema,
                            hintText: '',
                            prefixIcon: Icons.calendar_today_outlined,
                            suffixIcon: Icon(
                              Icons.edit_calendar_outlined,
                              size: 18,
                              color: warna.onSurfaceVariant,
                            ),
                          ),
                          child: Text(formatTanggalIso(_tanggalBayar)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Catatan (Opsional)',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-catatan-bayar'),
                        controller: _catatanController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: dekorasiInputForm(
                          tema,
                          hintText: 'Contoh: Transfer BCA / Listrik',
                          prefixIcon: Icons.notes_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: warna.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total dicatat',
                        style: teks.titleSmall?.copyWith(
                          color: warna.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatRupiah(totalSaatIni),
                        style: teks.titleMedium?.copyWith(
                          color: warna.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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
