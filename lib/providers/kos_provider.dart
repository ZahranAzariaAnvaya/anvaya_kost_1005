import 'package:flutter/foundation.dart';

import '../models/kamar.dart';
import '../models/pembayaran.dart';
import '../models/penghuni.dart';
import '../services/database_service.dart';
import '../services/kamar_api.dart';
import '../utils/format_tanggal.dart';

/// State utama operasional Anvaya Kost yang menggabungkan katalog kamar dari API
/// dengan data penghuni serta pembayaran bulanan dari SQLite.
class KosProvider extends ChangeNotifier {
  KosProvider({
    KamarApi? kamarApi,
    DatabaseService? databaseService,
  }) : _kamarApi = kamarApi ?? const KamarApi(),
       _databaseService = databaseService ?? DatabaseService();

  final KamarApi _kamarApi;
  final DatabaseService _databaseService;

  List<Kamar> _daftarKamar = const [];
  List<Penghuni> _daftarPenghuni = const [];
  List<Pembayaran> _daftarPembayaran = const [];
  bool _sedangMemuat = false;
  String? _pesanError;
  String _filterStatus = 'Semua';

  List<Kamar> get daftarKamar => _daftarKamar;
  List<Penghuni> get daftarPenghuni => _daftarPenghuni;
  List<Pembayaran> get daftarPembayaran => _daftarPembayaran;
  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;
  String get filterStatus => _filterStatus;

  /// Daftar kamar setelah difilter berdasarkan status (`Semua`, `Kosong`, `Terisi`).
  List<Kamar> get kamarTerfilter {
    if (_filterStatus == 'Kosong') {
      return [
        for (final kamar in _daftarKamar)
          if (!apakahKamarTerisi(kamar.id)) kamar,
      ];
    }
    if (_filterStatus == 'Terisi') {
      return [
        for (final kamar in _daftarKamar)
          if (apakahKamarTerisi(kamar.id)) kamar,
      ];
    }
    return _daftarKamar;
  }

  int get jumlahKamarTerisi {
    var total = 0;
    for (final kamar in _daftarKamar) {
      if (apakahKamarTerisi(kamar.id)) total++;
    }
    return total;
  }

  int get jumlahKamarKosong => _daftarKamar.length - jumlahKamarTerisi;

  /// Mengambil data awal dari SQLite dan REST API secara bersamaan.
  Future<void> muatAwal() async {
    if (_sedangMemuat) return;
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    await muatDataLokal();
    await muatKamarDariApi();
  }

  /// Memuat ulang data penghuni dan pembayaran dari SQLite lokal.
  Future<void> muatDataLokal() async {
    _daftarPenghuni = await _databaseService.ambilSemuaPenghuni();
    _daftarPembayaran = await _databaseService.ambilSemuaPembayaran();
    notifyListeners();
  }

  /// Mengambil daftar katalog kamar dari REST API.
  Future<void> muatKamarDariApi() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      _daftarKamar = await _kamarApi.ambilDaftarKamar();
    } catch (_) {
      _pesanError = 'Daftar kamar belum bisa dimuat.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  void ubahFilterStatus(String status) {
    if (_filterStatus == status) return;
    _filterStatus = status;
    notifyListeners();
  }

  /// Mengembalikan penghuni aktif untuk [kamarId], atau `null` jika kamar kosong.
  Penghuni? penghuniAktifUntukKamar(String kamarId) {
    for (final penghuni in _daftarPenghuni) {
      if (penghuni.kamarId == kamarId && penghuni.isAktif) {
        return penghuni;
      }
    }
    return null;
  }

  bool apakahKamarTerisi(String kamarId) {
    return penghuniAktifUntukKamar(kamarId) != null;
  }

  /// Seluruh riwayat penghuni (aktif maupun sudah keluar) untuk satu kamar.
  List<Penghuni> riwayatPenghuniKamar(String kamarId) {
    return [
      for (final penghuni in _daftarPenghuni)
        if (penghuni.kamarId == kamarId) penghuni,
    ];
  }

  /// Seluruh catatan pembayaran untuk satu [penghuniId].
  List<Pembayaran> pembayaranUntukPenghuni(int penghuniId) {
    return [
      for (final bayar in _daftarPembayaran)
        if (bayar.penghuniId == penghuniId) bayar,
    ];
  }

  /// Seluruh riwayat pembayaran dari semua penghuni yang pernah menempati [kamarId].
  List<Pembayaran> pembayaranUntukKamar(String kamarId) {
    final idPenghuniKamar = {
      for (final p in _daftarPenghuni)
        if (p.kamarId == kamarId && p.id != null) p.id!,
    };
    return [
      for (final bayar in _daftarPembayaran)
        if (idPenghuniKamar.contains(bayar.penghuniId)) bayar,
    ];
  }

  int totalPemasukanUntukBulan(String bulan) {
    var total = 0;
    for (final bayar in _daftarPembayaran) {
      if (bayar.bulan == bulan) {
        total += bayar.jumlah;
      }
    }
    return total;
  }

  /// Total nominal yang sudah dibayarkan oleh [penghuniId] pada periode [bulan].
  int totalDibayarPenghuniBulan(int penghuniId, String bulan) {
    var total = 0;
    for (final bayar in _daftarPembayaran) {
      if (bayar.penghuniId == penghuniId && bayar.bulan == bulan) {
        total += bayar.jumlah;
      }
    }
    return total;
  }

  /// Sisa tagihan sewa pokok kamar pada periode [bulan] (minimal 0 jika lunas).
  int sisaTagihanBulan(Kamar kamar, Penghuni penghuni, String bulan) {
    final penghuniId = penghuni.id;
    if (penghuniId == null) return kamar.hargaBulanan;
    final sisa = kamar.hargaBulanan - totalDibayarPenghuniBulan(penghuniId, bulan);
    return sisa > 0 ? sisa : 0;
  }

  /// Daftar periode (`YYYY-MM`) yang masih memiliki sisa tagihan mulai dari
  /// bulan masuk [penghuni] sampai [sampaiBulan].
  List<String> bulanBelumLunas(
    Kamar kamar,
    Penghuni penghuni,
    String sampaiBulan,
  ) {
    final mulai = parseBulanIso(bulanDariTanggalIso(penghuni.tanggalMasuk));
    final akhir = parseBulanIso(sampaiBulan);
    if (mulai == null || akhir == null || akhir.isBefore(mulai)) {
      return const [];
    }

    final belumLunas = <String>[];
    var kursor = mulai;
    while (!kursor.isAfter(akhir)) {
      final periode = formatBulanIso(kursor);
      if (sisaTagihanBulan(kamar, penghuni, periode) > 0) {
        belumLunas.add(periode);
      }
      kursor = DateTime(kursor.year, kursor.month + 1);
    }
    return belumLunas;
  }

  /// Total nominal sisa tagihan sejak bulan masuk hingga [sampaiBulan].
  int totalTunggakanSampai(
    Kamar kamar,
    Penghuni penghuni,
    String sampaiBulan,
  ) {
    var total = 0;
    for (final periode in bulanBelumLunas(kamar, penghuni, sampaiBulan)) {
      total += sisaTagihanBulan(kamar, penghuni, periode);
    }
    return total;
  }

  int get totalPemasukanSemua {
    var total = 0;
    for (final bayar in _daftarPembayaran) {
      total += bayar.jumlah;
    }
    return total;
  }

  /// Mencatat penghuni baru ke kamar yang masih kosong.
  Future<void> tambahPenghuni({
    required String kamarId,
    required String nama,
    required String noHp,
    required String tanggalMasuk,
  }) async {
    if (apakahKamarTerisi(kamarId)) {
      throw StateError('Kamar sudah memiliki penghuni aktif.');
    }

    final tersimpan = await _databaseService.tambahPenghuni(
      Penghuni(
        kamarId: kamarId,
        nama: nama,
        noHp: noHp,
        tanggalMasuk: tanggalMasuk,
      ),
    );
    _daftarPenghuni = [tersimpan, ..._daftarPenghuni];
    notifyListeners();
  }

  /// Menandai penghuni keluar agar kamar kembali kosong tanpa menghapus riwayat.
  Future<void> checkoutPenghuni(int penghuniId, String tanggalKeluar) async {
    await _databaseService.checkoutPenghuni(penghuniId, tanggalKeluar);
    _daftarPenghuni = [
      for (final p in _daftarPenghuni)
        if (p.id == penghuniId) p.copyWith(tanggalKeluar: tanggalKeluar) else p,
    ];
    notifyListeners();
  }

  /// Menghapus permanen data penghuni beserta pembayarannya dari SQLite.
  Future<void> hapusPenghuni(int penghuniId) async {
    await _databaseService.hapusPenghuni(penghuniId);
    _daftarPenghuni = [
      for (final p in _daftarPenghuni)
        if (p.id != penghuniId) p,
    ];
    _daftarPembayaran = [
      for (final b in _daftarPembayaran)
        if (b.penghuniId != penghuniId) b,
    ];
    notifyListeners();
  }

  /// Menambahkan satu catatan pembayaran bulanan ke SQLite.
  Future<void> tambahPembayaran({
    required int penghuniId,
    required String bulan,
    required int jumlah,
    required String tanggalBayar,
    String catatan = '',
  }) async {
    final tersimpan = await _databaseService.tambahPembayaran(
      Pembayaran(
        penghuniId: penghuniId,
        bulan: bulan,
        jumlah: jumlah,
        tanggalBayar: tanggalBayar,
        catatan: catatan,
      ),
    );
    _daftarPembayaran = [tersimpan, ..._daftarPembayaran];
    notifyListeners();
  }

  /// Menghapus satu catatan pembayaran dari SQLite.
  Future<void> hapusPembayaran(int pembayaranId) async {
    await _databaseService.hapusPembayaran(pembayaranId);
    _daftarPembayaran = [
      for (final b in _daftarPembayaran)
        if (b.id != pembayaranId) b,
    ];
    notifyListeners();
  }
}
