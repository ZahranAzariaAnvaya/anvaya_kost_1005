import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kamar.dart';

class KamarApi {
  const KamarApi({this.client});

  final http.Client? client;

  static final _url = Uri.https(
    'raw.githubusercontent.com',
    '/ZahranAzariaAnvaya/koskelola-api/main/kamar.json',
  );

  Future<List<Kamar>> ambilDaftarKamar() async {
    final respons = await (client?.get(_url) ?? http.get(_url)).timeout(
      const Duration(seconds: 12),
    );
    if (respons.statusCode != 200) {
      throw http.ClientException('Gagal memuat data kamar.', _url);
    }

    final data = jsonDecode(utf8.decode(respons.bodyBytes)) as List<dynamic>;
    return [
      for (final item in data) Kamar.fromJson(item as Map<String, dynamic>),
    ];
  }
}
