/// Representasi satu unit kamar kost yang diambil dari katalog REST API.
class Kamar {
  const Kamar({
    required this.id,
    required this.nomor,
    required this.tipe,
    required this.hargaBulanan,
    required this.fasilitas,
    required this.deskripsi,
    required this.fotoUrl,
  });

  final String id;
  final String nomor;
  final String tipe;
  final int hargaBulanan;
  final List<String> fasilitas;
  final String deskripsi;
  final String fotoUrl;

  /// Mengubah satu objek JSON kamar dari API menjadi instance [Kamar].
  factory Kamar.fromJson(Map<String, dynamic> json) {
    final daftarFasilitas = (json['fasilitas'] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList(growable: false);

    return Kamar(
      id: (json['id'] as String?) ?? 'K${json['nomor']}',
      nomor: json['nomor'] as String,
      tipe: json['tipe'] as String,
      hargaBulanan: json['harga_bulanan'] as int,
      fasilitas: daftarFasilitas,
      deskripsi: (json['deskripsi'] as String?) ?? '',
      fotoUrl: json['foto_url'] as String,
    );
  }
}
