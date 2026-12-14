import 'dart:async';

import 'package:anvaya_kost_1005/pages/login_page.dart';
import 'package:anvaya_kost_1005/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthService implements AuthService {
  final _controller = StreamController<AkunPengelola?>.broadcast();
  AkunPengelola? _akun;

  bool gagalMasuk = false;
  String? emailMasukTerakhir;
  String? emailDaftarTerakhir;

  @override
  Stream<AkunPengelola?> get perubahanStatusAuth => _controller.stream;

  @override
  AkunPengelola? get akunSaatIni => _akun;

  @override
  Future<void> masuk({required String email, required String password}) async {
    if (gagalMasuk) {
      throw const AuthException('Email atau kata sandi salah.');
    }
    emailMasukTerakhir = email;
    _akun = AkunPengelola(uid: 'uid-1', email: email);
    _controller.add(_akun);
  }

  @override
  Future<void> daftar({required String email, required String password}) async {
    emailDaftarTerakhir = email;
    _akun = AkunPengelola(uid: 'uid-2', email: email);
    _controller.add(_akun);
  }

  @override
  Future<void> keluar() async {
    _akun = null;
    _controller.add(null);
  }
}

void main() {
  test('FirebaseAuthService memetakan kode error ke bahasa Indonesia', () {
    expect(
      FirebaseAuthService.pesanErrorDariKode('invalid-email'),
      'Format email tidak valid.',
    );
    expect(
      FirebaseAuthService.pesanErrorDariKode('invalid-credential'),
      'Email atau kata sandi salah.',
    );
    expect(
      FirebaseAuthService.pesanErrorDariKode('email-already-in-use'),
      'Email ini sudah terdaftar. Silakan masuk.',
    );
    expect(
      FirebaseAuthService.pesanErrorDariKode('weak-password'),
      'Kata sandi terlalu lemah (minimal 6 karakter).',
    );
  });

  testWidgets('LoginPage memvalidasi input dan menampilkan error autentikasi', (
    tester,
  ) async {
    final auth = _FakeAuthService()..gagalMasuk = true;

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: auth)),
    );

    // Submit kosong menampilkan pesan validasi
    await tester.tap(find.byKey(const ValueKey('tombol-masuk')));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);

    // Sandi tanpa huruf ditolak validasi
    await tester.enterText(
      find.byKey(const ValueKey('input-email-login')),
      'owner@anvaya.id',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-password-login')),
      '123456',
    );
    await tester.tap(find.byKey(const ValueKey('tombol-masuk')));
    await tester.pumpAndSettle();
    expect(
      find.text('Kata sandi harus mengandung huruf dan angka.'),
      findsOneWidget,
    );

    // Login gagal menampilkan pesan AuthException dari service
    await tester.enterText(
      find.byKey(const ValueKey('input-password-login')),
      'anvaya123',
    );
    await tester.tap(find.byKey(const ValueKey('tombol-masuk')));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('Pengguna dapat membuka RegisterPage dan mendaftarkan akun baru', (
    tester,
  ) async {
    final auth = _FakeAuthService();

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: auth)),
    );

    await tester.tap(find.byKey(const ValueKey('tombol-ke-daftar')));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun Pengelola'), findsOneWidget);

    // Konfirmasi password tidak cocok ditolak validasi
    await tester.enterText(
      find.byKey(const ValueKey('input-email-daftar')),
      'baru@anvaya.id',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-password-daftar')),
      'rahasia1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-konfirmasi-password')),
      'berbeda1',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('tombol-daftar')));
    await tester.tap(find.byKey(const ValueKey('tombol-daftar')));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);

    // Konfirmasi password cocok memanggil daftar() dan menutup halaman registrasi
    await tester.enterText(
      find.byKey(const ValueKey('input-konfirmasi-password')),
      'rahasia1',
    );
    await tester.tap(find.byKey(const ValueKey('tombol-daftar')));
    await tester.pumpAndSettle();

    expect(auth.emailDaftarTerakhir, 'baru@anvaya.id');
    expect(find.text('Buat Akun Pengelola'), findsNothing);
  });
}
