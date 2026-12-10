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
