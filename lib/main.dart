import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/daftar_kamar_page.dart';
import 'providers/kos_provider.dart';
import 'providers/tema_provider.dart';
import 'services/database_service.dart';
import 'services/kamar_api.dart';
import 'services/preferences_service.dart';

void main() {
  runApp(const AnvayaKostApp());
}

class AnvayaKostApp extends StatelessWidget {
  const AnvayaKostApp({
    super.key,
    this.kamarApi = const KamarApi(),
    this.databaseService,
    this.preferencesService,
  });

  final KamarApi kamarApi;
  final DatabaseService? databaseService;
  final PreferencesService? preferencesService;

  static const _warnaBibit = Color(0xFF735438);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              TemaProvider(preferencesService: preferencesService)..muatTema(),
        ),
        ChangeNotifierProvider(
          create: (_) => KosProvider(
            kamarApi: kamarApi,
            databaseService: databaseService,
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final modeTema = context.watch<TemaProvider>().themeMode;

          return MaterialApp(
            title: 'Anvaya Kost 1005',
            themeMode: modeTema,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: _warnaBibit,
                brightness: Brightness.light,
              ),
              fontFamily: 'Poppins',
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: _warnaBibit,
                brightness: Brightness.dark,
              ),
              fontFamily: 'Poppins',
            ),
            home: DaftarKamarPage(kamarApi: kamarApi),
          );
        },
      ),
    );
  }
}
