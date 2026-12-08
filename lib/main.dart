import 'package:flutter/material.dart';

import 'pages/daftar_kamar_page.dart';
import 'services/kamar_api.dart';

void main() {
  runApp(const AnvayaKostApp());
}

class AnvayaKostApp extends StatelessWidget {
  const AnvayaKostApp({super.key, this.kamarApi = const KamarApi()});

  final KamarApi kamarApi;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anvaya Kost 1005',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF735438)),
        fontFamily: 'Poppins',
      ),
      home: DaftarKamarPage(kamarApi: kamarApi),
    );
  }
}
