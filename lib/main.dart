import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/kos_provider.dart';
import 'providers/tema_provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/kamar_api.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AnvayaKostApp());
}

class AnvayaKostApp extends StatelessWidget {
  const AnvayaKostApp({
    super.key,
    this.kamarApi = const KamarApi(),
    this.databaseService,
    this.preferencesService,
    this.authService = const FirebaseAuthService(),
  });

  final KamarApi kamarApi;
  final DatabaseService? databaseService;
  final PreferencesService? preferencesService;
  final AuthService authService;

  static const _primary = Color(0xFF8A401F);
  static const _secondary = Color(0xFF7E5444);
  static const _secondaryContainer = Color(0xFFFFEDE7);
  static const _tertiary = Color(0xFF2E6A4F);
  static const _tertiaryContainer = Color(0xFFE3F2EA);
  static const _surfaceLight = Color(0xFFFCF9F4);
  static const _surfaceContainerLight = Color(0xFFF0EDE9);
  static const _outlineVariantLight = Color(0xFFE6DFD7);
  static const _onSurfaceLight = Color(0xFF31302D);

  ThemeData _temaTerang() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: _secondaryContainer,
      onPrimaryContainer: _primary,
      secondary: _secondary,
      onSecondary: Colors.white,
      secondaryContainer: _secondaryContainer,
      onSecondaryContainer: _primary,
      tertiary: _tertiary,
      onTertiary: Colors.white,
      tertiaryContainer: _tertiaryContainer,
      onTertiaryContainer: _tertiary,
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: _surfaceLight,
      onSurface: _onSurfaceLight,
      onSurfaceVariant: Color(0xFF6B625B),
      outline: Color(0xFF87736B),
      outlineVariant: _outlineVariantLight,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: _surfaceContainerLight,
      surfaceContainerHigh: Color(0xFFEAE5DF),
      surfaceContainerHighest: Color(0xFFE2DCD5),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: _surfaceLight,
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: _surfaceLight,
        foregroundColor: _onSurfaceLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: _secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: terpilih ? FontWeight.w600 : FontWeight.w500,
            color: terpilih ? _primary : const Color(0xFF6B625B),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return IconThemeData(
            color: terpilih ? _primary : const Color(0xFF6B625B),
          );
        }),
      ),
    );
  }

  ThemeData _temaGelap() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primary,
        brightness: Brightness.dark,
      ),
      fontFamily: 'Poppins',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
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
            theme: _temaTerang(),
            darkTheme: _temaGelap(),
            home: _GerbangAuth(authService: authService),
          );
        },
      ),
    );
  }
}

/// Menentukan halaman awal berdasarkan status login dari [AuthService.perubahanStatusAuth].
class _GerbangAuth extends StatelessWidget {
  const _GerbangAuth({required this.authService});

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AkunPengelola?>(
      stream: authService.perubahanStatusAuth,
      initialData: authService.akunSaatIni,
      builder: (context, snapshot) {
        final akun = snapshot.data;
        if (akun == null) {
          return LoginPage(authService: authService);
        }
        return HomePage(akun: akun);
      },
    );
  }
}
