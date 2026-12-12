/// Mengubah [DateTime] menjadi string format ISO `YYYY-MM-DD` untuk SQLite.
String formatTanggalIso(DateTime tanggal) {
  final bulan = tanggal.month.toString().padLeft(2, '0');
  final hari = tanggal.day.toString().padLeft(2, '0');
  return '${tanggal.year}-$bulan-$hari';
}

/// Mengubah [DateTime] menjadi string periode bulan `YYYY-MM`.
String formatBulanIso(DateTime tanggal) {
  final bulan = tanggal.month.toString().padLeft(2, '0');
  return '${tanggal.year}-$bulan';
}

/// Mengambil bagian `YYYY-MM` dari tanggal ISO `YYYY-MM-DD`.
String bulanDariTanggalIso(String tanggalIso) {
  final bersih = tanggalIso.trim();
  return bersih.length >= 7 ? bersih.substring(0, 7) : bersih;
}

/// Memecah string periode `YYYY-MM` menjadi [DateTime] hari ke-1,
/// atau mengembalikan `null` jika formatnya tidak valid.
DateTime? parseBulanIso(String bulan) {
  final cocok = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(bulan.trim());
  if (cocok == null) return null;
  final tahun = int.parse(cocok.group(1)!);
  final angkaBulan = int.parse(cocok.group(2)!);
  if (angkaBulan < 1 || angkaBulan > 12) return null;
  return DateTime(tahun, angkaBulan);
}
