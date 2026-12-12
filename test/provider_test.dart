import 'package:anvaya_kost_1005/models/pembayaran.dart';
import 'package:anvaya_kost_1005/models/penghuni.dart';
import 'package:anvaya_kost_1005/providers/kos_provider.dart';
import 'package:anvaya_kost_1005/providers/tema_provider.dart';
import 'package:anvaya_kost_1005/services/database_service.dart';
import 'package:anvaya_kost_1005/services/kamar_api.dart';
import 'package:anvaya_kost_1005/services/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeDatabaseService implements DatabaseService {
  final List<Penghuni> _penghuni = [];
  final List<Pembayaran> _pembayaran = [];
  int _nextPenghuniId = 1;
  int _nextPembayaranId = 1;

  @override
  Future<List<Penghuni>> ambilSemuaPenghuni() async => List.of(_penghuni);

  @override
  Future<Penghuni> tambahPenghuni(Penghuni penghuni) async {
    final baru = penghuni.copyWith(id: _nextPenghuniId++);
    _penghuni.insert(0, baru);
    return baru;
  }

  @override
  Future<void> checkoutPenghuni(int id, String tanggalKeluar) async {
    final idx = _penghuni.indexWhere((p) => p.id == id);
    if (idx != -1) {
      _penghuni[idx] = _penghuni[idx].copyWith(tanggalKeluar: tanggalKeluar);
    }
  }

  @override
  Future<void> hapusPenghuni(int id) async {
    _penghuni.removeWhere((p) => p.id == id);
    _pembayaran.removeWhere((b) => b.penghuniId == id);
  }

  @override
  Future<List<Pembayaran>> ambilSemuaPembayaran() async => List.of(_pembayaran);

  @override
  Future<Pembayaran> tambahPembayaran(Pembayaran pembayaran) async {
    final baru = Pembayaran(
      id: _nextPembayaranId++,
      penghuniId: pembayaran.penghuniId,
      bulan: pembayaran.bulan,
      jumlah: pembayaran.jumlah,
      tanggalBayar: pembayaran.tanggalBayar,
      catatan: pembayaran.catatan,
    );
    _pembayaran.insert(0, baru);
    return baru;
  }

  @override
  Future<void> hapusPembayaran(int id) async {
    _pembayaran.removeWhere((b) => b.id == id);
  }
}

class FakePreferencesService implements PreferencesService {
  bool modeGelap = false;

  @override
  Future<bool> muatModeGelap() async => modeGelap;

  @override
  Future<void> simpanModeGelap(bool isDark) async {
    modeGelap = isDark;
  }
}

const _duaKamarJson = '''
[
  {
    "id": "K01",
    "nomor": "01",
    "tipe": "Standar",
    "harga_bulanan": 650000,
    "fasilitas": ["Kasur"],
    "deskripsi": "Kamar 01",
    "foto_url": "https://example.test/k01.jpg"
  },
  {
    "id": "K02",
    "nomor": "02",
    "tipe": "Premium",
    "harga_bulanan": 900000,
    "fasilitas": ["Kasur", "AC"],
    "deskripsi": "Kamar 02",
    "foto_url": "https://example.test/k02.jpg"
  }
]
''';

void main() {
  test('KosProvider mengelola status kamar, penghuni, dan riwayat pembayaran', () async {
    final client = MockClient((_) async => http.Response(_duaKamarJson, 200));
    addTearDown(client.close);

    final provider = KosProvider(
      kamarApi: KamarApi(client: client),
      databaseService: FakeDatabaseService(),
    );

    await provider.muatAwal();
    expect(provider.daftarKamar.length, 2);
    expect(provider.jumlahKamarKosong, 2);
    expect(provider.jumlahKamarTerisi, 0);

    // Tambah penghuni ke K01
    await provider.tambahPenghuni(
      kamarId: 'K01',
      nama: 'Rina',
      noHp: '0811111111',
      tanggalMasuk: '2026-12-01',
    );
    expect(provider.apakahKamarTerisi('K01'), isTrue);
    expect(provider.penghuniAktifUntukKamar('K01')?.nama, 'Rina');
    expect(provider.jumlahKamarTerisi, 1);
    expect(provider.jumlahKamarKosong, 1);

    // Tidak boleh ada dua penghuni aktif di kamar yang sama
    await expectLater(
      provider.tambahPenghuni(
        kamarId: 'K01',
        nama: 'Sari',
        noHp: '0822222222',
        tanggalMasuk: '2026-12-05',
      ),
      throwsStateError,
    );

    // Catat pembayaran untuk penghuni aktif
    final idRina = provider.penghuniAktifUntukKamar('K01')!.id!;
    await provider.tambahPembayaran(
      penghuniId: idRina,
      bulan: '2026-12',
      jumlah: 650000,
      tanggalBayar: '2026-12-02',
    );
    expect(provider.totalPemasukanUntukBulan('2026-12'), 650000);

    // Check-out penghuni -> kamar kembali kosong, tapi riwayat pembayaran tetap ada
    await provider.checkoutPenghuni(idRina, '2026-12-20');
    expect(provider.apakahKamarTerisi('K01'), isFalse);
    expect(provider.pembayaranUntukKamar('K01').length, 1);

    // Hapus pembayaran
    final idBayar = provider.pembayaranUntukKamar('K01').first.id!;
    await provider.hapusPembayaran(idBayar);
    expect(provider.pembayaranUntukKamar('K01'), isEmpty);
  });

  test('TemaProvider memuat dan menyimpan pilihan mode gelap', () async {
    final prefs = FakePreferencesService()..modeGelap = true;
    final temaProvider = TemaProvider(preferencesService: prefs);

    await temaProvider.muatTema();
    expect(temaProvider.isDarkMode, isTrue);
    expect(temaProvider.themeMode, ThemeMode.dark);

    await temaProvider.ubahTema(false);
    expect(temaProvider.isDarkMode, isFalse);
    expect(temaProvider.themeMode, ThemeMode.light);
    expect(prefs.modeGelap, isFalse);
  });

  test('KosProvider menghitung sisa tagihan bulanan saat cicilan', () async {
    final client = MockClient((_) async => http.Response(_duaKamarJson, 200));
    addTearDown(client.close);

    final provider = KosProvider(
      kamarApi: KamarApi(client: client),
      databaseService: FakeDatabaseService(),
    );
    await provider.muatAwal();

    await provider.tambahPenghuni(
      kamarId: 'K01',
      nama: 'Dina',
      noHp: '0813333333',
      tanggalMasuk: '2026-12-01',
    );
    final kamar01 = provider.daftarKamar.first;
    final dina = provider.penghuniAktifUntukKamar('K01')!;

    expect(provider.sisaTagihanBulan(kamar01, dina, '2026-12'), 650000);

    await provider.tambahPembayaran(
      penghuniId: dina.id!,
      bulan: '2026-12',
      jumlah: 300000,
      tanggalBayar: '2026-12-05',
    );
    expect(provider.totalDibayarPenghuniBulan(dina.id!, '2026-12'), 300000);
    expect(provider.sisaTagihanBulan(kamar01, dina, '2026-12'), 350000);

    await provider.tambahPembayaran(
      penghuniId: dina.id!,
      bulan: '2026-12',
      jumlah: 400000,
      tanggalBayar: '2026-12-10',
    );
    expect(provider.sisaTagihanBulan(kamar01, dina, '2026-12'), 0);
  });

  test('KosProvider mendeteksi bulan tertunggak sejak tanggal masuk', () async {
    final client = MockClient((_) async => http.Response(_duaKamarJson, 200));
    addTearDown(client.close);

    final provider = KosProvider(
      kamarApi: KamarApi(client: client),
      databaseService: FakeDatabaseService(),
    );
    await provider.muatAwal();

    await provider.tambahPenghuni(
      kamarId: 'K01',
      nama: 'Queen',
      noHp: '08123456789',
      tanggalMasuk: '2026-10-28',
    );

    final kamar01 = provider.daftarKamar.first;
    final queen = provider.penghuniAktifUntukKamar('K01')!;

    // Baru bayar bulan Desember 2026, padahal masuk sejak Oktober 2026
    await provider.tambahPembayaran(
      penghuniId: queen.id!,
      bulan: '2026-12',
      jumlah: 650000,
      tanggalBayar: '2026-12-12',
    );

    expect(
      provider.bulanBelumLunas(kamar01, queen, '2026-12'),
      ['2026-10', '2026-11'],
    );
    expect(provider.totalTunggakanSampai(kamar01, queen, '2026-12'), 1300000);
  });
}
