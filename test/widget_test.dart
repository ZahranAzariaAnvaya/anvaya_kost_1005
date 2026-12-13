import 'dart:async';

import 'package:anvaya_kost_1005/main.dart';
import 'package:anvaya_kost_1005/models/pembayaran.dart';
import 'package:anvaya_kost_1005/models/penghuni.dart';
import 'package:anvaya_kost_1005/pages/daftar_kamar_page.dart';
import 'package:anvaya_kost_1005/pages/dashboard_page.dart';
import 'package:anvaya_kost_1005/pages/pengaturan_page.dart';
import 'package:anvaya_kost_1005/services/auth_service.dart';
import 'package:anvaya_kost_1005/services/database_service.dart';
import 'package:anvaya_kost_1005/services/kamar_api.dart';
import 'package:anvaya_kost_1005/services/preferences_service.dart';
import 'package:anvaya_kost_1005/utils/format_tanggal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeAuthService implements AuthService {
  _FakeAuthService({
    AkunPengelola? akunAwal = const AkunPengelola(
      uid: 'uid-test',
      email: 'pengelola@anvaya.id',
    ),
  }) : _akun = akunAwal;

  final _controller = StreamController<AkunPengelola?>.broadcast();
  AkunPengelola? _akun;

  @override
  Stream<AkunPengelola?> get perubahanStatusAuth => _controller.stream;

  @override
  AkunPengelola? get akunSaatIni => _akun;

  @override
  Future<void> masuk({required String email, required String password}) async {
    _akun = AkunPengelola(uid: 'uid-login', email: email);
    _controller.add(_akun);
  }

  @override
  Future<void> daftar({required String email, required String password}) async {
    _akun = AkunPengelola(uid: 'uid-daftar', email: email);
    _controller.add(_akun);
  }

  @override
  Future<void> keluar() async {
    _akun = null;
    _controller.add(null);
  }
}

class _FakePreferencesService implements PreferencesService {
  bool modeGelap = false;

  @override
  Future<bool> muatModeGelap() async => modeGelap;

  @override
  Future<void> simpanModeGelap(bool isDark) async {
    modeGelap = isDark;
  }
}

class _FakeDatabaseService implements DatabaseService {
  _FakeDatabaseService({
    List<Penghuni> penghuniAwal = const [],
    List<Pembayaran> pembayaranAwal = const [],
  }) : _penghuni = List.of(penghuniAwal),
       _pembayaran = List.of(pembayaranAwal) {
    _nextPenghuniId = _penghuni.length + 1;
    _nextPembayaranId = _pembayaran.length + 1;
  }

  final List<Penghuni> _penghuni;
  final List<Pembayaran> _pembayaran;
  late int _nextPenghuniId;
  late int _nextPembayaranId;

  @override
  Future<List<Penghuni>> ambilSemuaPenghuni() async => List.of(_penghuni);

  @override
  Future<Penghuni> tambahPenghuni(Penghuni penghuni) async {
    final baru = penghuni.copyWith(id: _nextPenghuniId++);
    _penghuni.insert(0, baru);
    return baru;
  }

  @override
  Future<void> checkoutPenghuni(int id, String tanggalKeluar) async {
    final idx = _penghuni.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _penghuni[idx] = _penghuni[idx].copyWith(tanggalKeluar: tanggalKeluar);
    }
  }

  @override
  Future<void> hapusPenghuni(int id) async {
    _penghuni.removeWhere((p) => p.id == id);
    _pembayaran.removeWhere((b) => b.penghuniId == id);
  }

  @override
  Future<List<Pembayaran>> ambilSemuaPembayaran() async => List.of(_pembayaran);

  @override
  Future<Pembayaran> tambahPembayaran(Pembayaran pembayaran) async {
    final baru = Pembayaran(
      id: _nextPembayaranId++,
      penghuniId: pembayaran.penghuniId,
      bulan: pembayaran.bulan,
      jumlah: pembayaran.jumlah,
      tanggalBayar: pembayaran.tanggalBayar,
      catatan: pembayaran.catatan,
    );
    _pembayaran.insert(0, baru);
    return baru;
  }

  @override
  Future<void> hapusPembayaran(int id) async {
    _pembayaran.removeWhere((b) => b.id == id);
  }
}

const _contohKamarJson = '''
[
  {
    "id": "K01",
    "nomor": "01",
    "tipe": "Standar",
    "harga_bulanan": 650000,
    "fasilitas": ["Kasur", "Lemari", "Meja Belajar"],
    "deskripsi": "Kamar standar untuk satu penghuni dengan fasilitas dasar.",
    "foto_url": "https://example.test/kamar-01.jpg"
  },
  {
    "id": "K02",
    "nomor": "02",
    "tipe": "Premium",
    "harga_bulanan": 900000,
    "fasilitas": ["Kasur", "AC"],
    "deskripsi": "Kamar premium dengan AC.",
    "foto_url": "https://example.test/kamar-02.jpg"
  }
]
''';

void main() {
  testWidgets('Daftar kamar dapat dimuat ulang setelah error', (tester) async {
    var jumlahPermintaan = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      jumlahPermintaan++;
      if (jumlahPermintaan == 1) {
        return http.Response('', 503);
      }
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: _FakeDatabaseService(),
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daftar kamar belum bisa dimuat.'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(DaftarKamarPage),
        matching: find.text('Coba Lagi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Rp650.000 / bulan'), findsOneWidget);
    expect(jumlahPermintaan, 2);
  });

  testWidgets('Mengetuk kartu kamar membuka halaman detail kamar', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: _FakeDatabaseService(),
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kamar 01'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Kamar'), findsOneWidget);
    expect(find.text('Tipe Standar'), findsOneWidget);
    expect(find.text('Kasur'), findsOneWidget);
    expect(find.text('Lemari'), findsOneWidget);
    expect(find.text('Meja Belajar'), findsOneWidget);
  });

  testWidgets('Filter status menampilkan kamar kosong dan terisi dengan benar', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final db = _FakeDatabaseService(
      penghuniAwal: const [
        Penghuni(
          id: 1,
          kamarId: 'K01',
          nama: 'Andi',
          noHp: '08123456789',
          tanggalMasuk: '2026-12-01',
        ),
      ],
    );

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: db,
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Penghuni: Andi'), findsOneWidget);
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Kamar 02'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('filter-status')),
        matching: find.text('Kosong'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsNothing);
    expect(find.text('Kamar 02'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('filter-status')),
        matching: find.text('Terisi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Kamar 02'), findsNothing);
  });

  testWidgets('Pengelola dapat mencatat penghuni masuk dan check-out', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: _FakeDatabaseService(),
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kamar 01'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Catat Penghuni Masuk'));
    await tester.tap(find.text('Catat Penghuni Masuk'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('input-nama-penghuni')),
      'Budi',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-hp-penghuni')),
      '081234567890',
    );
    await tester.tap(find.text('Simpan Penghuni'));
    await tester.pumpAndSettle();

    expect(find.text('Penghuni Aktif'), findsOneWidget);
    expect(find.text('Budi'), findsOneWidget);

    await tester.ensureVisible(find.text('Check-out Penghuni'));
    await tester.tap(find.text('Check-out Penghuni'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ya, Check-out'));
    await tester.pumpAndSettle();

    expect(find.text('Kamar Kosong'), findsOneWidget);
    expect(find.text('Riwayat Penghuni Sebelumnya'), findsOneWidget);
  });

  testWidgets('Pengelola dapat mencatat dan menghapus pembayaran dengan geser', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final db = _FakeDatabaseService(
      penghuniAwal: const [
        Penghuni(
          id: 1,
          kamarId: 'K01',
          nama: 'Andi',
          noHp: '08123456789',
          tanggalMasuk: '2026-12-01',
        ),
      ],
    );

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: db,
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kamar 01'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Catat Pembayaran'));
    await tester.tap(find.text('Catat Pembayaran'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('input-catatan-bayar')),
      'Transfer BCA',
    );
    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.tap(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Transfer BCA'), findsOneWidget);

    final kartuBayar = find.ancestor(
      of: find.textContaining('Transfer BCA'),
      matching: find.byType(Dismissible),
    );
    expect(kartuBayar, findsOneWidget);
    await tester.ensureVisible(kartuBayar);
    await tester.drag(kartuBayar, const Offset(-500, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(
      find.text('Belum ada catatan pembayaran untuk kamar ini.'),
      findsOneWidget,
    );
  });

  testWidgets('Cicilan menampilkan sisa tagihan dan biaya tambahan digabung', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final db = _FakeDatabaseService(
      penghuniAwal: const [
        Penghuni(
          id: 1,
          kamarId: 'K01',
          nama: 'Andi',
          noHp: '08123456789',
          tanggalMasuk: '2026-12-01',
        ),
      ],
    );

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: db,
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kamar 01'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Catat Pembayaran'));
    await tester.tap(find.text('Catat Pembayaran'));
    await tester.pumpAndSettle();

    // Cicilan pertama: 300.000
    await tester.enterText(
      find.byKey(const ValueKey('input-nominal-bayar')),
      '300000',
    );
    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.tap(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cicilan • Kurang Rp350.000'), findsOneWidget);

    // Tunggu SnackBar menghilang sebelum membuka form pembayaran kedua
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Buka form lagi: nominal otomatis terisi sisa 350000 + biaya tambahan 50000
    await tester.ensureVisible(find.text('Catat Pembayaran'));
    await tester.tap(find.text('Catat Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.text('350000'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('input-biaya-tambahan')),
      '50000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-catatan-bayar')),
      'Listrik',
    );
    await tester.ensureVisible(find.text('Simpan Pembayaran'));
    await tester.tap(find.text('Simpan Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lunas'), findsOneWidget);
    expect(find.text('Rp400.000'), findsOneWidget);
    expect(find.textContaining('Tambahan Rp50.000 (Listrik)'), findsOneWidget);
  });

  testWidgets('Navigasi tab menampilkan Dashboard ringkasan kos', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final db = _FakeDatabaseService(
      penghuniAwal: const [
        Penghuni(
          id: 1,
          kamarId: 'K01',
          nama: 'Andi',
          noHp: '08123456789',
          tanggalMasuk: '2026-12-01',
        ),
      ],
    );

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: db,
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Kos'), findsOneWidget);
    expect(find.text('Kamar Terisi'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Andi'),
      200,
      scrollable: find.descendant(
        of: find.byType(DashboardPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Andi'), findsOneWidget);
  });

  testWidgets('Pengguna dapat beralih tampilan List dan Grid di Daftar Kamar', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: _FakeDatabaseService(),
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsNothing);

    await tester.tap(find.byTooltip('Tampilan Grid'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Kamar 02'), findsOneWidget);

    await tester.tap(find.byTooltip('Tampilan List'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('Dashboard dapat mengganti periode bulan pemasukan', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final sekarang = DateTime.now();
    final bulanLalu = formatBulanIso(
      DateTime(sekarang.year, sekarang.month - 1),
    );

    final db = _FakeDatabaseService(
      penghuniAwal: const [
        Penghuni(
          id: 1,
          kamarId: 'K01',
          nama: 'Andi',
          noHp: '08123456789',
          tanggalMasuk: '2026-11-01',
        ),
      ],
      pembayaranAwal: [
        Pembayaran(
          id: 1,
          penghuniId: 1,
          bulan: bulanLalu,
          jumlah: 650000,
          tanggalBayar: '$bulanLalu-05',
        ),
      ],
    );

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: db,
        preferencesService: _FakePreferencesService(),
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Rp0'), findsOneWidget);

    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('Periode $bulanLalu'), findsOneWidget);
    expect(find.text('Rp650.000'), findsOneWidget);
  });

  testWidgets('Halaman Profil mengubah dan menyimpan Mode Gelap', (
    tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(_contohKamarJson, 200);
    });
    addTearDown(client.close);

    final prefs = _FakePreferencesService();

    await tester.pumpWidget(
      AnvayaKostApp(
        kamarApi: KamarApi(client: client),
        databaseService: _FakeDatabaseService(),
        preferencesService: prefs,
        authService: _FakeAuthService(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Pengelola Anvaya Kost'), findsOneWidget);
    expect(find.text('Mode Gelap'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(prefs.modeGelap, isTrue);
  });

  testWidgets(
    'Detail kamar mendeteksi tunggakan bulan sebelumnya dan form memvalidasi periode',
    (tester) async {
      final client = MockClient(
        (_) async => http.Response(_contohKamarJson, 200),
      );
      addTearDown(client.close);

      final sekarang = DateTime.now();
      final duaBulanLalu = DateTime(sekarang.year, sekarang.month - 2, 15);
      final tigaBulanLalu = DateTime(sekarang.year, sekarang.month - 3, 1);
      final satuBulanLalu = DateTime(sekarang.year, sekarang.month - 1, 1);
      final bulanMasuk = formatBulanIso(duaBulanLalu);
      final bulanTengah = formatBulanIso(satuBulanLalu);
      final bulanSekarang = formatBulanIso(sekarang);
      final bulanSebelumMasuk = formatBulanIso(tigaBulanLalu);

      final db = _FakeDatabaseService(
        penghuniAwal: [
          Penghuni(
            id: 1,
            kamarId: 'K01',
            nama: 'Queen',
            noHp: '08123456789',
            tanggalMasuk: formatTanggalIso(duaBulanLalu),
          ),
        ],
        pembayaranAwal: [
          Pembayaran(
            id: 1,
            penghuniId: 1,
            bulan: bulanSekarang,
            jumlah: 650000,
            tanggalBayar: formatTanggalIso(sekarang),
          ),
        ],
      );

      await tester.pumpWidget(
        AnvayaKostApp(
          kamarApi: KamarApi(client: client),
          databaseService: db,
          preferencesService: _FakePreferencesService(),
          authService: _FakeAuthService(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kamar 01'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Nunggak 2 bln'), findsOneWidget);
      expect(find.text('$bulanMasuk, $bulanTengah'), findsOneWidget);

      await tester.ensureVisible(find.text('Catat Pembayaran'));
      await tester.tap(find.text('Catat Pembayaran'));
      await tester.pumpAndSettle();

      // Periode default otomatis mengarah ke bulan tertunggak paling awal
      expect(find.text(bulanMasuk), findsOneWidget);

      // Periode sebelum bulan masuk ditolak validasi
      await tester.enterText(
        find.byKey(const ValueKey('input-bulan-bayar')),
        bulanSebelumMasuk,
      );
      await tester.ensureVisible(find.text('Simpan Pembayaran'));
      await tester.tap(find.text('Simpan Pembayaran'));
      await tester.pumpAndSettle();

      expect(
        find.text('Periode tidak boleh sebelum bulan masuk ($bulanMasuk).'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Gerbang authStateChanges menampilkan LoginPage saat belum masuk dan kembali ke Login saat keluar',
    (tester) async {
      final client = MockClient(
        (_) async => http.Response(_contohKamarJson, 200),
      );
      addTearDown(client.close);

      final auth = _FakeAuthService(akunAwal: null);

      await tester.pumpWidget(
        AnvayaKostApp(
          kamarApi: KamarApi(client: client),
          databaseService: _FakeDatabaseService(),
          preferencesService: _FakePreferencesService(),
          authService: auth,
        ),
      );
      await tester.pumpAndSettle();

      // Saat belum login, gerbang menampilkan LoginPage
      expect(find.text('Masuk untuk mengelola operasional kos'), findsOneWidget);
      expect(find.text('Daftar kamar'), findsNothing);

      // Login berhasil mengarahkan otomatis ke HomePage via authStateChanges
      await tester.enterText(
        find.byKey(const ValueKey('input-email-login')),
        'owner@anvaya.id',
      );
      await tester.enterText(
        find.byKey(const ValueKey('input-password-login')),
        'rahasia1',
      );
      await tester.tap(find.byKey(const ValueKey('tombol-masuk')));
      await tester.pumpAndSettle();

      expect(find.text('Daftar kamar'), findsOneWidget);

      // Tab Profil menampilkan email akun aktif dan tombol Keluar Akun berfungsi
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('owner@anvaya.id'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('tombol-keluar')),
        200,
        scrollable: find.descendant(
          of: find.byType(PengaturanPage),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('tombol-keluar')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      expect(find.text('Masuk untuk mengelola operasional kos'), findsOneWidget);
    },
  );
}
