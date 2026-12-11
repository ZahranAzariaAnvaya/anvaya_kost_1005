import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kamar.dart';
import '../providers/kos_provider.dart';
import '../utils/format_tanggal.dart';

/// Formulir untuk mencatat penghuni baru yang masuk ke sebuah [Kamar] kosong.
class FormPenghuniPage extends StatefulWidget {
  const FormPenghuniPage({super.key, required this.kamar});

  final Kamar kamar;

  @override
  State<FormPenghuniPage> createState() => _FormPenghuniPageState();
}

class _FormPenghuniPageState extends State<FormPenghuniPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _noHpController = TextEditingController();

  DateTime _tanggalMasuk = DateTime.now();
  bool _sedangMenyimpan = false;

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  InputDecoration _dekorasiInput(
    ThemeData tema, {
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final warna = tema.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: warna.outlineVariant),
    );

    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: warna.surface,
      prefixIcon: Icon(prefixIcon, size: 20, color: warna.onSurfaceVariant),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: warna.primary, width: 1.5),
      ),
    );
  }

  Future<void> _pilihTanggalMasuk() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggalMasuk,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (dipilih != null) {
      setState(() {
        _tanggalMasuk = dipilih;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      await context.read<KosProvider>().tambahPenghuni(
        kamarId: widget.kamar.id,
        nama: _namaController.text.trim(),
        noHp: _noHpController.text.trim(),
        tanggalMasuk: formatTanggalIso(_tanggalMasuk),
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

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: IconButton(
              tooltip: 'Kembali',
              style: IconButton.styleFrom(
                backgroundColor: warna.surfaceContainer,
                shape: const CircleBorder(),
              ),
              icon: const Icon(Icons.arrow_back, size: 20),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        title: Text(
          'Penghuni Kamar ${widget.kamar.nomor}',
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
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: warna.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.bed_outlined,
                          color: warna.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Catat penghuni masuk untuk Kamar ${widget.kamar.nomor} '
                          '(${widget.kamar.tipe}).',
                          style: teks.bodySmall?.copyWith(
                            color: warna.onSurfaceVariant,
                          ),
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
                        'Nama Lengkap',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-nama-penghuni'),
                        controller: _namaController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _dekorasiInput(
                          tema,
                          hintText: 'Masukkan nama penghuni',
                          prefixIcon: Icons.person_outline,
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Nama penghuni wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nomor HP / WhatsApp',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('input-hp-penghuni'),
                        controller: _noHpController,
                        keyboardType: TextInputType.phone,
                        decoration: _dekorasiInput(
                          tema,
                          hintText: 'Contoh: 081234567890',
                          prefixIcon: Icons.phone_outlined,
                        ),
                        validator: (nilai) {
                          final bersih = nilai?.trim() ?? '';
                          if (bersih.isEmpty) {
                            return 'Nomor HP wajib diisi.';
                          }
                          if (bersih.length < 8) {
                            return 'Nomor HP minimal 8 digit.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tanggal Masuk',
                        style: teks.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pilihTanggalMasuk,
                        borderRadius: BorderRadius.circular(10),
                        child: InputDecorator(
                          decoration: _dekorasiInput(
                            tema,
                            hintText: '',
                            prefixIcon: Icons.calendar_today_outlined,
                            suffixIcon: Icon(
                              Icons.edit_calendar_outlined,
                              size: 18,
                              color: warna.onSurfaceVariant,
                            ),
                          ),
                          child: Text(formatTanggalIso(_tanggalMasuk)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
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
                    _sedangMenyimpan ? 'Menyimpan...' : 'Simpan Penghuni',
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
