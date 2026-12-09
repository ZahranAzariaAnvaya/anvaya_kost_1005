import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

/// Mengelola pengaturan tema terang/gelap yang disimpan di [PreferencesService].
class TemaProvider extends ChangeNotifier {
  TemaProvider({PreferencesService? preferencesService})
    : _preferencesService = preferencesService ?? PreferencesService();

  final PreferencesService _preferencesService;

  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  /// Membaca preferensi tema tersimpan saat aplikasi dibuka.
  Future<void> muatTema() async {
    _isDarkMode = await _preferencesService.muatModeGelap();
    notifyListeners();
  }

  /// Mengubah mode tema dan menyimpannya ke [SharedPreferences].
  Future<void> ubahTema(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    await _preferencesService.simpanModeGelap(isDark);
  }
}
