import 'package:anvaya_kost_1005/models/pembayaran.dart';
import 'package:anvaya_kost_1005/models/penghuni.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Penghuni.toMap dan fromMap menjaga seluruh field termasuk status aktif', () {
    const penghuni = Penghuni(
      id: 1,
      kamarId: 'K03',
      nama: 'Budi Santoso',
      noHp: '081234567890',
      tanggalMasuk: '2026-12-01',
    );

    expect(penghuni.isAktif, isTrue);

    final hasil = Penghuni.fromMap(penghuni.toMap());
    expect(hasil.id, 1);
    expect(hasil.kamarId, 'K03');
    expect(hasil.nama, 'Budi Santoso');
    expect(hasil.noHp, '081234567890');
    expect(hasil.tanggalMasuk, '2026-12-01');
    expect(hasil.tanggalKeluar, isNull);
    expect(hasil.isAktif, isTrue);

    final keluar = hasil.copyWith(tanggalKeluar: '2026-12-30');
    expect(keluar.isAktif, isFalse);
  });

  test('Pembayaran.toMap dan fromMap memetakan data transaksi bulanan', () {
    const pembayaran = Pembayaran(
      id: 10,
      penghuniId: 1,
      bulan: '2026-12',
      jumlah: 750000,
      tanggalBayar: '2026-12-02',
      catatan: 'Transfer BCA',
    );

    final hasil = Pembayaran.fromMap(pembayaran.toMap());
    expect(hasil.id, 10);
    expect(hasil.penghuniId, 1);
    expect(hasil.bulan, '2026-12');
    expect(hasil.jumlah, 750000);
    expect(hasil.tanggalBayar, '2026-12-02');
    expect(hasil.catatan, 'Transfer BCA');
  });
}
