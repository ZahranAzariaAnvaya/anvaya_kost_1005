import 'package:anvaya_kost_1005/main.dart';
import 'package:anvaya_kost_1005/models/pembayaran.dart';
import 'package:anvaya_kost_1005/models/penghuni.dart';
import 'package:anvaya_kost_1005/services/database_service.dart';
import 'package:anvaya_kost_1005/services/kamar_api.dart';
import 'package:anvaya_kost_1005/services/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakePreferencesService implements PreferencesService {
  @override
  Future<bool> muatModeGelap() async => false;

  @override
  Future<void> simpanModeGelap(bool isDark) async {}
}

class _FakeDatabaseService implements DatabaseService {
  _FakeDatabaseService({List<Penghuni> penghuniAwal = const []})
    : _penghuni = List.of(penghuniAwal);

  final List<Penghuni> _penghuni;
  final List<Pembayaran> _pembayaran = [];

  @override
  Future<List<Penghuni>> ambilSemuaPenghuni() async => List.of(_penghuni);

  @override
  Future<Penghuni> tambahPenghuni(Penghuni penghuni) async => penghuni;

  @override
  Future<void> checkoutPenghuni(int id, String tanggalKeluar) async {}

  @override
  Future<void> hapusPenghuni(int id) async {}

  @override
  Future<List<Pembayaran>> ambilSemuaPembayaran() async => List.of(_pembayaran);

  @override
  Future<Pembayaran> tambahPembayaran(Pembayaran pembayaran) async => pembayaran;

  @override
  Future<void> hapusPembayaran(int id) async {}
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
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daftar kamar belum bisa dimuat.'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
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
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kamar 01'));
    await tester.pumpAndSettle();

    expect(
      find.text('Kamar standar untuk satu penghuni dengan fasilitas dasar.'),
      findsOneWidget,
    );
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Penghuni: Andi'), findsOneWidget);
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Kamar 02'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Kosong'));
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsNothing);
    expect(find.text('Kamar 02'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Terisi'));
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Kamar 02'), findsNothing);
  });
}
