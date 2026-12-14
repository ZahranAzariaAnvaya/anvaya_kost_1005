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

/// Titik masuk aplikasi: siapkan binding Flutter dan inisialisasi Firebase
/// sebelum menjalankan widget utama.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const AnvayaKostApp());
}

/// Widget akar aplikasi Anvaya Kost 1005 yang mendaftarkan Provider global,
/// tema terang/gelap, dan gerbang autentikasi.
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

  static const _primaryDark = Color(0xFFF3A68C);
  static const _surfaceDark = Color(0xFF14110F);
  static const _surfaceCardDark = Color(0xFF1E1916);
  static const _surfaceContainerDark = Color(0xFF29231F);
  static const _outlineVariantDark = Color(0xFF332C27);
  static const _onSurfaceDark = Color(0xFFF4EDE7);
  static const _onSurfaceVariantDark = Color(0xFFABA198);

  ThemeData _bangunTema({
    required ColorScheme scheme,
    required Color navBackground,
    required Color navMuted,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Poppins',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: terpilih ? FontWeight.w600 : FontWeight.w500,
            color: terpilih ? scheme.primary : navMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final terpilih = states.contains(WidgetState.selected);
          return IconThemeData(
            color: terpilih ? scheme.primary : navMuted,
          );
        }),
      ),
    );
  }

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

    return _bangunTema(
      scheme: scheme,
      navBackground: Colors.white,
      navMuted: const Color(0xFF6B625B),
    );
  }

  ThemeData _temaGelap() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _primaryDark,
      onPrimary: Color(0xFF421909),
      primaryContainer: Color(0xFF3E261D),
      onPrimaryContainer: Color(0xFFF6B7A0),
      secondary: Color(0xFFD1B3A4),
      onSecondary: Color(0xFF3A271E),
      secondaryContainer: Color(0xFF382720),
      onSecondaryContainer: _primaryDark,
      tertiary: Color(0xFFFEBC74),
      onTertiary: Color(0xFF422806),
      tertiaryContainer: Color(0xFF3B2B16),
      onTertiaryContainer: Color(0xFFFEBC74),
      error: Color(0xFFFF8A80),
      onError: Color(0xFF560A06),
      errorContainer: Color(0xFF5A1814),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: _surfaceDark,
      onSurface: _onSurfaceDark,
      onSurfaceVariant: _onSurfaceVariantDark,
      outline: Color(0xFF82776E),
      outlineVariant: _outlineVariantDark,
      surfaceContainerLowest: _surfaceCardDark,
      surfaceContainerLow: Color(0xFF231E1A),
      surfaceContainer: _surfaceContainerDark,
      surfaceContainerHigh: Color(0xFF322B26),
      surfaceContainerHighest: Color(0xFF3C342E),
    );

    return _bangunTema(
      scheme: scheme,
      navBackground: const Color(0xFF191513),
      navMuted: _onSurfaceVariantDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Daftarkan layanan dan state bersama (Provider) agar bisa diakses di semua halaman.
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
          // Pantau perubahan tema agar mode terang/gelap langsung diterapkan.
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
