import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan pengaturan sederhana menggunakan [SharedPreferences].
class PreferencesService {
  static const kunciModeGelap = 'mode_gelap';

  Future<bool> muatModeGelap() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kunciModeGelap) ?? false;
  }

  Future<void> simpanModeGelap(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kunciModeGelap, isDark);
  }
}
