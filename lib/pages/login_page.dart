import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/komponen_auth.dart';
import '../widgets/komponen_form.dart';
import 'register_page.dart';

/// Halaman masuk pengelola kos menggunakan email dan kata sandi Firebase.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _sembunyikanSandi = true;
  bool _sedangProses = false;
  String? _pesanError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Memvalidasi email/sandi lalu masuk ke Firebase; jika sukses, [_GerbangAuth]
  /// di `main.dart` otomatis mengarahkan ke [HomePage].
  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangProses = true;
      _pesanError = null;
    });

    try {
      await widget.authService.masuk(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _pesanError = e.pesan);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _pesanError = 'Gagal masuk. Periksa koneksi lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sedangProses = false);
      }
    }
  }

  /// Membuka halaman pendaftaran akun baru.
  void _bukaHalamanDaftar() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterPage(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final teks = tema.textTheme;
    final warna = tema.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/logo_anvaya.png',
                        width: 60,
                        height: 60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Anvaya Kost 1005',
                    textAlign: TextAlign.center,
                    style: teks.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Masuk untuk mengelola operasional kos',
                    textAlign: TextAlign.center,
                    style: teks.bodyMedium?.copyWith(
                      color: warna.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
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
                            'Email Pengelola',
                            style: teks.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: const ValueKey('input-email-login'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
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
                            key: const ValueKey('input-password-login'),
                            controller: _passwordController,
                            obscureText: _sembunyikanSandi,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _masuk(),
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
                          if (_pesanError != null) ...[
                            const SizedBox(height: 14),
                            KotakErrorAuth(pesan: _pesanError!),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const ValueKey('tombol-masuk'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _sedangProses ? null : _masuk,
                            child: _sedangProses
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Masuk'),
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
                        'Belum punya akun?',
                        style: teks.bodyMedium?.copyWith(
                          color: warna.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('tombol-ke-daftar'),
                        onPressed: _sedangProses ? null : _bukaHalamanDaftar,
                        child: const Text('Daftar'),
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
