import 'package:anvaya_kost_1005/main.dart';
import 'package:anvaya_kost_1005/services/kamar_api.dart';
import 'package:anvaya_kost_1005/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakePreferencesService implements PreferencesService {
  @override
  Future<bool> muatModeGelap() async => false;

  @override
  Future<void> simpanModeGelap(bool isDark) async {}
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
}
