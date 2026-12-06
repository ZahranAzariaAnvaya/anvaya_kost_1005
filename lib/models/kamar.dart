class Kamar {
  const Kamar({
    required this.nomor,
    required this.tipe,
    required this.hargaBulanan,
    required this.fotoUrl,
  });

  final String nomor;
  final String tipe;
  final int hargaBulanan;
  final String fotoUrl;

  factory Kamar.fromJson(Map<String, dynamic> json) {
    return Kamar(
      nomor: json['nomor'] as String,
      tipe: json['tipe'] as String,
      hargaBulanan: json['harga_bulanan'] as int,
      fotoUrl: json['foto_url'] as String,
    );
  }
}
