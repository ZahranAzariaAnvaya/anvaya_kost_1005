import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kamar.dart';

/// Layanan REST API untuk mengambil katalog kamar dari repositori JSON GitHub.
class KamarApi {
  const KamarApi({this.client});

  final http.Client? client;

  static final _url = Uri.https(
    'raw.githubusercontent.com',
    '/ZahranAzariaAnvaya/koskelola-api/main/kamar.json',
  );

  /// Mengambil daftar kamar dengan HTTP GET, batas waktu 12 detik, dan validasi status 200.
  Future<List<Kamar>> ambilDaftarKamar() async {
    final respons = await (client?.get(_url) ?? http.get(_url)).timeout(
      const Duration(seconds: 12),
    );
    // Pastikan respons server sukses (200 OK) sebelum memecah JSON.
    if (respons.statusCode != 200) {
      throw http.ClientException('Gagal memuat data kamar.', _url);
    }

    // Ubah bytes UTF-8 menjadi List JSON lalu cetak menjadi daftar objek Kamar.
    final data = jsonDecode(utf8.decode(respons.bodyBytes)) as List<dynamic>;
    return [
      for (final item in data) Kamar.fromJson(item as Map<String, dynamic>),
    ];
  }
}
