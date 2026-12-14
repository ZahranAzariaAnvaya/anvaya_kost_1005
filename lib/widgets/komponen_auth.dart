import 'package:flutter/material.dart';

/// Validasi standar alamat email pada halaman masuk dan registrasi.
String? validasiEmailAuth(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Email wajib diisi.';
  final polaEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!polaEmail.hasMatch(teks)) return 'Masukkan format email yang valid.';
  return null;
}

/// Validasi minimal 6 karakter dan wajib kombinasi huruf serta angka.
String? validasiKataSandiAuth(String? nilai) {
  final teks = nilai ?? '';
  if (teks.isEmpty) return 'Kata sandi wajib diisi.';
  if (teks.length < 6) return 'Kata sandi minimal 6 karakter.';
  final adaHuruf = RegExp(r'[A-Za-z]').hasMatch(teks);
  final adaAngka = RegExp(r'[0-9]').hasMatch(teks);
  if (!adaHuruf || !adaAngka) {
    return 'Kata sandi harus mengandung huruf dan angka.';
  }
  return null;
}

/// Kotak ringkas untuk menampilkan pesan error autentikasi secara jelas di form.
class KotakErrorAuth extends StatelessWidget {
  const KotakErrorAuth({super.key, required this.pesan});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warna.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: warna.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              pesan,
              style: tema.textTheme.bodySmall?.copyWith(
                color: warna.onErrorContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
