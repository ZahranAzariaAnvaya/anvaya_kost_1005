import 'package:anvaya_kost_1005/models/kamar.dart';
import 'package:anvaya_kost_1005/utils/format_rupiah.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Kamar.fromJson memetakan seluruh field dari API dengan benar', () {
    final kamar = Kamar.fromJson({
      'id': 'K05',
      'nomor': '05',
      'tipe': 'Premium',
      'harga_bulanan': 900000,
      'fasilitas': ['Kasur', 'AC', 'Kamar Mandi Dalam'],
      'deskripsi': 'Kamar premium dengan AC dan kamar mandi dalam.',
      'foto_url': 'https://example.test/kamar-05.jpg',
    });

    expect(kamar.id, 'K05');
    expect(kamar.nomor, '05');
    expect(kamar.tipe, 'Premium');
    expect(kamar.hargaBulanan, 900000);
    expect(kamar.fasilitas, ['Kasur', 'AC', 'Kamar Mandi Dalam']);
    expect(kamar.deskripsi, 'Kamar premium dengan AC dan kamar mandi dalam.');
    expect(kamar.fotoUrl, 'https://example.test/kamar-05.jpg');
  });

  test('formatRupiah memformat angka nominal ke format titik ribuan', () {
    expect(formatRupiah(650000), 'Rp650.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });
}
