import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/pembayaran.dart';
import '../models/penghuni.dart';

/// Layanan penyimpanan lokal SQLite untuk data penghuni dan pembayaran bulanan.
class DatabaseService {
  Database? _database;

  static const _namaDatabase = 'anvaya_kost.db';
  static const _versiDatabase = 1;

  /// Membuka koneksi SQLite `anvaya_kost.db` dan membuat tabel jika belum ada.
  Future<Database> _ambilDatabase() async {
    final dbSaatIni = _database;
    if (dbSaatIni != null) return dbSaatIni;

    final folderDb = await getDatabasesPath();
    final lokasi = path.join(folderDb, _namaDatabase);

    final dbBaru = await openDatabase(
      lokasi,
      version: _versiDatabase,
      onConfigure: (db) async {
        // Aktifkan foreign key agar relasi `pembayaran` -> `penghuni` terjaga.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE penghuni (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kamar_id TEXT NOT NULL,
            nama TEXT NOT NULL,
            no_hp TEXT NOT NULL,
            tanggal_masuk TEXT NOT NULL,
            tanggal_keluar TEXT
          )
        ''');
        // ON DELETE CASCADE otomatis menghapus riwayat bayar saat riwayat penghuni dihapus.
        await db.execute('''
          CREATE TABLE pembayaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            penghuni_id INTEGER NOT NULL,
            bulan TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            tanggal_bayar TEXT NOT NULL,
            catatan TEXT NOT NULL DEFAULT '',
            FOREIGN KEY (penghuni_id) REFERENCES penghuni (id) ON DELETE CASCADE
          )
        ''');
      },
    );

    _database = dbBaru;
    return dbBaru;
  }

  /// Mengambil seluruh catatan penghuni dari yang paling baru.
  Future<List<Penghuni>> ambilSemuaPenghuni() async {
    final db = await _ambilDatabase();
    final baris = await db.query('penghuni', orderBy: 'id DESC');
    return [for (final item in baris) Penghuni.fromMap(item)];
  }

  /// Menyimpan penghuni baru dan mengembalikan objek dengan `id` dari SQLite.
  Future<Penghuni> tambahPenghuni(Penghuni penghuni) async {
    final db = await _ambilDatabase();
    final idBaru = await db.insert('penghuni', penghuni.toMap());
    return penghuni.copyWith(id: idBaru);
  }

  /// Mengisi kolom `tanggal_keluar` tanpa menghapus catatan penghuni maupun pembayarannya.
  Future<void> checkoutPenghuni(int id, String tanggalKeluar) async {
    final db = await _ambilDatabase();
    await db.update(
      'penghuni',
      {'tanggal_keluar': tanggalKeluar},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus satu baris penghuni (beserta pembayarannya karena ON DELETE CASCADE).
  Future<void> hapusPenghuni(int id) async {
    final db = await _ambilDatabase();
    await db.delete('penghuni', where: 'id = ?', whereArgs: [id]);
  }

  /// Mengambil seluruh catatan pembayaran bulanan dari yang paling baru.
  Future<List<Pembayaran>> ambilSemuaPembayaran() async {
    final db = await _ambilDatabase();
    final baris = await db.query('pembayaran', orderBy: 'id DESC');
    return [for (final item in baris) Pembayaran.fromMap(item)];
  }

  /// Menyimpan satu catatan pembayaran baru ke tabel `pembayaran`.
  Future<Pembayaran> tambahPembayaran(Pembayaran pembayaran) async {
    final db = await _ambilDatabase();
    final idBaru = await db.insert('pembayaran', pembayaran.toMap());
    return Pembayaran(
      id: idBaru,
      penghuniId: pembayaran.penghuniId,
      bulan: pembayaran.bulan,
      jumlah: pembayaran.jumlah,
      tanggalBayar: pembayaran.tanggalBayar,
      catatan: pembayaran.catatan,
    );
  }

  /// Menghapus satu catatan pembayaran berdasarkan [id].
  Future<void> hapusPembayaran(int id) async {
    final db = await _ambilDatabase();
    await db.delete('pembayaran', where: 'id = ?', whereArgs: [id]);
  }
}
