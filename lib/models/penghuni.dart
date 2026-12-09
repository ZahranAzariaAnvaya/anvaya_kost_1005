/// Representasi data penghuni kamar kost yang disimpan di SQLite.
class Penghuni {
  const Penghuni({
    this.id,
    required this.kamarId,
    required this.nama,
    required this.noHp,
    required this.tanggalMasuk,
    this.tanggalKeluar,
  });

  final int? id;
  final String kamarId;
  final String nama;
  final String noHp;
  final String tanggalMasuk;
  final String? tanggalKeluar;

  /// Bernilai `true` selama penghuni belum check-out (`tanggalKeluar == null`).
  bool get isAktif => tanggalKeluar == null;

  Penghuni copyWith({
    int? id,
    String? kamarId,
    String? nama,
    String? noHp,
    String? tanggalMasuk,
    String? tanggalKeluar,
  }) {
    return Penghuni(
      id: id ?? this.id,
      kamarId: kamarId ?? this.kamarId,
      nama: nama ?? this.nama,
      noHp: noHp ?? this.noHp,
      tanggalMasuk: tanggalMasuk ?? this.tanggalMasuk,
      tanggalKeluar: tanggalKeluar ?? this.tanggalKeluar,
    );
  }

  /// Mengubah objek [Penghuni] menjadi Map untuk disimpan ke tabel SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'kamar_id': kamarId,
      'nama': nama,
      'no_hp': noHp,
      'tanggal_masuk': tanggalMasuk,
      'tanggal_keluar': tanggalKeluar,
    };
  }

  /// Membentuk objek [Penghuni] dari satu baris hasil query SQLite.
  factory Penghuni.fromMap(Map<String, dynamic> map) {
    return Penghuni(
      id: map['id'] as int?,
      kamarId: map['kamar_id'] as String,
      nama: map['nama'] as String,
      noHp: map['no_hp'] as String,
      tanggalMasuk: map['tanggal_masuk'] as String,
      tanggalKeluar: map['tanggal_keluar'] as String?,
    );
  }
}
