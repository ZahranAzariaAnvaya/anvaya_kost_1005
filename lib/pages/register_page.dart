import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/komponen_auth.dart';
import '../widgets/komponen_form.dart';

/// Halaman registrasi akun pengelola kos baru menggunakan Firebase Authentication.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();

  bool _sembunyikanSandi = true;
  bool _sembunyikanKonfirmasi = true;
  bool _sedangProses = false;
  String? _pesanError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  /// Mendaftarkan akun baru ke Firebase Authentication lalu menutup halaman registrasi
  /// agar gerbang auth langsung membuka [HomePage].
  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangProses = true;
      _pesanError = null;
    });

    try {
      await widget.authService.daftar(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _pesanError = e.pesan);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _pesanError = 'Gagal mendaftar. Periksa koneksi lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sedangProses = false);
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
        leading: const TombolKembali(),
        title: Text(
          'Daftar Akun',
          style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Buat Akun Pengelola',
                    style: teks.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Daftarkan email dan kata sandi untuk mengakses operasional Anvaya Kost.',
                    style: teks.bodyMedium?.copyWith(
                      color: warna.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: warna.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: warna.outlineVariant),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Email',
                            style: teks.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const ValueKey('input-email-daftar'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: dekorasiInputForm(
                              tema,
                              hintText: 'Contoh: pengelola@anvaya.id',
                              prefixIcon: Icons.email_outlined,
                            ),
                            validator: validasiEmailAuth,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Kata Sandi',
                            style: teks.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const ValueKey('input-password-daftar'),
                            controller: _passwordController,
                            obscureText: _sembunyikanSandi,
                            textInputAction: TextInputAction.next,
                            decoration: dekorasiInputForm(
                              tema,
                              hintText: 'Minimal 6 karakter, huruf & angka',
                              prefixIcon: Icons.lock_outline,
                              suffixIcon: IconButton(
                                tooltip: _sembunyikanSandi
                                    ? 'Tampilkan kata sandi'
                                    : 'Sembunyikan kata sandi',
                                icon: Icon(
                                  _sembunyikanSandi
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _sembunyikanSandi = !_sembunyikanSandi;
                                  });
                                },
                              ),
                            ),
                            validator: validasiKataSandiAuth,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Konfirmasi Kata Sandi',
                            style: teks.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const ValueKey('input-konfirmasi-password'),
                            controller: _konfirmasiController,
                            obscureText: _sembunyikanKonfirmasi,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _daftar(),
                            decoration: dekorasiInputForm(
                              tema,
                              hintText: 'Ulangi kata sandi',
                              prefixIcon: Icons.lock_reset_outlined,
                              suffixIcon: IconButton(
                                tooltip: _sembunyikanKonfirmasi
                                    ? 'Tampilkan kata sandi'
                                    : 'Sembunyikan kata sandi',
                                icon: Icon(
                                  _sembunyikanKonfirmasi
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _sembunyikanKonfirmasi =
                                        !_sembunyikanKonfirmasi;
                                  });
                                },
                              ),
                            ),
                            validator: (nilai) {
                              if ((nilai ?? '').isEmpty) {
                                return 'Konfirmasi kata sandi wajib diisi.';
                              }
                              if (nilai != _passwordController.text) {
                                return 'Konfirmasi kata sandi tidak cocok.';
                              }
                              return null;
                            },
                          ),
                          if (_pesanError != null) ...[
                            const SizedBox(height: 14),
                            KotakErrorAuth(pesan: _pesanError!),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const ValueKey('tombol-daftar'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _sedangProses ? null : _daftar,
                            child: _sedangProses
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Daftar Akun'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun?',
                        style: teks.bodyMedium?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _sedangProses
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Masuk'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
