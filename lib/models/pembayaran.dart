/// Representasi satu catatan pembayaran sewa bulanan di SQLite.
class Pembayaran {
  const Pembayaran({
    this.id,
    required this.penghuniId,
    required this.bulan,
    required this.jumlah,
    required this.tanggalBayar,
    this.catatan = '',
  });

  final int? id;
  final int penghuniId;
  final String bulan;
  final int jumlah;
  final String tanggalBayar;
  final String catatan;

  /// Mengubah objek [Pembayaran] menjadi Map untuk disimpan ke tabel SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'penghuni_id': penghuniId,
      'bulan': bulan,
      'jumlah': jumlah,
      'tanggal_bayar': tanggalBayar,
      'catatan': catatan,
    };
  }

  /// Membentuk objek [Pembayaran] dari satu baris hasil query SQLite.
  factory Pembayaran.fromMap(Map<String, dynamic> map) {
    return Pembayaran(
      id: map['id'] as int?,
      penghuniId: map['penghuni_id'] as int,
      bulan: map['bulan'] as String,
      jumlah: map['jumlah'] as int,
      tanggalBayar: map['tanggal_bayar'] as String,
      catatan: (map['catatan'] as String?) ?? '',
    );
  }
}
