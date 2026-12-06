import 'package:anvaya_kost_1005/main.dart';
import 'package:anvaya_kost_1005/services/kamar_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('Daftar kamar dapat dimuat ulang setelah error', (tester) async {
    var jumlahPermintaan = 0;
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      jumlahPermintaan++;
      if (jumlahPermintaan == 1) {
        return http.Response('', 503);
      }

      return http.Response('''
        [{
          "nomor": "01",
          "tipe": "Standar",
          "harga_bulanan": 650000,
          "foto_url": "https://example.test/kamar01.png"
        }]
        ''', 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(AnvayaKostApp(kamarApi: KamarApi(client: client)));
    await tester.pumpAndSettle();
    expect(find.text('Daftar kamar belum bisa dimuat.'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kamar 01'), findsOneWidget);
    expect(find.text('Rp650.000 / bulan'), findsOneWidget);
    expect(jumlahPermintaan, 2);
  });
}
