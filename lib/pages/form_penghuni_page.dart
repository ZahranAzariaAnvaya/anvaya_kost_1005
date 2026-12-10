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

    return Scaffold(
      appBar: AppBar(title: Text('Penghuni Kamar ${widget.kamar.nomor}')),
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
                  'Catat penghuni masuk untuk Kamar ${widget.kamar.nomor} '
                  '(${widget.kamar.tipe}).',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Contoh: Budi Santoso',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Nama penghuni wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noHpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP / WhatsApp',
                    hintText: 'Contoh: 081234567890',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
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
                InkWell(
                  onTap: _pilihTanggalMasuk,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Masuk',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatTanggalIso(_tanggalMasuk)),
                  ),
                ),
                const SizedBox(height: 24),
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
