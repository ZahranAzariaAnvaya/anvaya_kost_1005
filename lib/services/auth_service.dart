import 'package:firebase_auth/firebase_auth.dart';

/// Ringkasan identitas akun pengelola yang sedang login.
class AkunPengelola {
  const AkunPengelola({required this.uid, required this.email});

  final String uid;
  final String email;
}

/// Kesalahan autentikasi dengan pesan berbahasa Indonesia yang siap ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

/// Kontrak layanan autentikasi pengelola kos agar mudah diuji dengan fake di test.
abstract interface class AuthService {
  Stream<AkunPengelola?> get perubahanStatusAuth;

  AkunPengelola? get akunSaatIni;

  Future<void> masuk({required String email, required String password});

  Future<void> daftar({required String email, required String password});

  Future<void> keluar();
}

/// Implementasi [AuthService] menggunakan Firebase Authentication email/password.
class FirebaseAuthService implements AuthService {
  const FirebaseAuthService({FirebaseAuth? auth}) : _customAuth = auth;

  final FirebaseAuth? _customAuth;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  AkunPengelola? _konversiUser(User? user) {
    if (user == null) return null;
    return AkunPengelola(uid: user.uid, email: user.email ?? '');
  }

  /// Mengubah kode error [FirebaseAuthException] menjadi pesan yang mudah dipahami pengguna.
  static String pesanErrorDariKode(String kode) {
    switch (kode) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan lalu coba lagi.';
      case 'operation-not-allowed':
        return 'Login email/kata sandi belum diaktifkan di Firebase Console.';
      default:
        return 'Autentikasi gagal. Periksa data lalu coba lagi.';
    }
  }

  @override
  Stream<AkunPengelola?> get perubahanStatusAuth =>
      _auth.authStateChanges().map(_konversiUser);

  @override
  AkunPengelola? get akunSaatIni => _konversiUser(_auth.currentUser);

  @override
  Future<void> masuk({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorDariKode(e.code));
    } catch (_) {
      throw const AuthException(
        'Terjadi kendala saat masuk. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  @override
  Future<void> daftar({required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanErrorDariKode(e.code));
    } catch (_) {
      throw const AuthException(
        'Terjadi kendala saat mendaftar. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  @override
  Future<void> keluar() => _auth.signOut();
}
