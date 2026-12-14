# Anvaya Kost 1005

Aplikasi Android berbasis **Flutter** untuk membantu pemilik atau pengelola kos mencatat serta memantau operasional kos harian secara terstruktur dalam satu perangkat.

> Proyek Tugas Akhir Mata Kuliah **Aplikasi Mobile (DIF61144)** & **Praktikum Aplikasi Mobile (DIF61145)**  
> Departemen Informatika, Fakultas Teknologi Informasi, Universitas Andalas

---

## Identitas Proyek

- **Nama Aplikasi:** Anvaya Kost 1005
- **Nama Proyek:** `anvaya_kost_1005`
- **Application ID:** `dev.appmob.zahran.anvaya_kost_1005`
- **Repositori Katalog API:** [`ZahranAzariaAnvaya/koskelola-api`](https://github.com/ZahranAzariaAnvaya/koskelola-api)

---

## Fitur Utama

- **Autentikasi Pengelola (Firebase Authentication):** Login, registrasi akun baru, logout dengan konfirmasi, pesan error berbahasa Indonesia, serta gerbang `authStateChanges` sebelum masuk ke halaman utama.
- **Katalog 20 Kamar (REST API):** Mengambil daftar kamar dari JSON melalui `HTTP GET` dengan tampilan **List** dan **Grid**, filter status (`Semua`, `Kosong`, `Terisi`), pull-to-refresh, serta penanganan kondisi *loading*, data, kosong, dan *error* dengan tombol **Coba Lagi**.
- **Detail Kamar & Manajemen Penghuni (SQLite):** Transisi foto `Hero`, fasilitas kamar, pencatatan penghuni masuk, proses *check-out* dengan tetap menyimpan riwayat penghuni sebelumnya.
- **Pencatatan Pembayaran & Deteksi Tunggakan:** Mendukung cicilan, biaya tambahan, penghapusan catatan dengan *swipe-to-delete* (`Dismissible`), deteksi otomatis bulan tertunggak sejak tanggal masuk (`bulanBelumLunas`), serta validasi format periode (`YYYY-MM`).
- **Dashboard Ringkasan Kos:** Memantau pemasukan bulanan berdasarkan periode yang dipilih, persentase tingkat keterisian kamar, jumlah kamar terisi/kosong, dan daftar penghuni aktif.
- **Profil & Tema Aplikasi:** Menampilkan email akun pengelola yang aktif, ringkasan data lokal, muat ulang katalog API, tombol keluar akun, serta saklar **Mode Gelap** yang tersimpan dengan `SharedPreferences`.

---

## Arsitektur & Struktur Folder

```text
lib/
├── main.dart                  # Inisialisasi Firebase, MultiProvider, Tema, dan _GerbangAuth
├── models/
│   ├── kamar.dart             # Model Kamar + Kamar.fromJson
│   ├── penghuni.dart          # Model Penghuni (SQLite toMap/fromMap)
│   └── pembayaran.dart        # Model Pembayaran (SQLite toMap/fromMap)
├── providers/
│   ├── kos_provider.dart      # State bersama kamar, penghuni, pembayaran, dan tunggakan
│   └── tema_provider.dart     # State Mode Gelap/Terang
├── services/
│   ├── auth_service.dart      # Abstraksi AuthService & FirebaseAuthService
│   ├── database_service.dart  # Pengelolaan SQLite (anvaya_kost.db versi 1)
│   ├── kamar_api.dart         # Pengambilan katalog kamar via HTTP GET
│   └── preferences_service.dart # Penyimpanan key 'mode_gelap' di SharedPreferences
├── pages/
│   ├── login_page.dart        # Halaman masuk pengelola
│   ├── register_page.dart     # Halaman pendaftaran akun pengelola
│   ├── home_page.dart         # Navigasi utama 3 tab (Kamar, Dashboard, Profil)
│   ├── daftar_kamar_page.dart # Daftar kamar mode List & Grid + filter
│   ├── detail_kamar_page.dart # Detail kamar, status penghuni, & riwayat bayar
│   ├── form_penghuni_page.dart# Formulir catat penghuni masuk
│   ├── form_pembayaran_page.dart # Formulir catat pembayaran & validasi periode
│   ├── dashboard_page.dart    # Ringkasan pemasukan & keterisian per periode
│   └── pengaturan_page.dart   # Profil pengelola, Mode Gelap, & Keluar Akun
├── utils/
│   ├── format_rupiah.dart     # Pemformatan nominal Rupiah
│   └── format_tanggal.dart    # Helper tanggal & periode YYYY-MM
└── widgets/
    ├── gambar_kamar.dart      # Gambar jaringan dengan Hero, loading, & fallback
    ├── komponen_auth.dart     # Validator & kotak error autentikasi
    └── komponen_form.dart     # TombolKembali & dekorasi input form
```

---

## Layanan Eksternal & Penyimpanan Lokal

- **REST API Katalog Kamar (`GET`):**  
  `https://raw.githubusercontent.com/ZahranAzariaAnvaya/koskelola-api/main/kamar.json`
- **Firebase Authentication:**  
  Autentikasi Email/Password pada proyek `anvaya-kost-1005`.
- **SQLite (`anvaya_kost.db`, versi `1`):**
  - Tabel `penghuni` (`id`, `kamar_id`, `nama`, `no_hp`, `tanggal_masuk`, `tanggal_keluar`)
  - Tabel `pembayaran` (`id`, `penghuni_id` FK `ON DELETE CASCADE`, `bulan`, `jumlah`, `tanggal_bayar`, `catatan`)
- **SharedPreferences:**
  - `mode_gelap` (`bool`, default `false`)

---

## Menjalankan & Menguji Proyek

1. Pasang dependensi:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi di emulator/perangkat Android:
   ```bash
   flutter run
   ```
3. Jalankan analisis statis dan seluruh unit/widget test (memakai `MockClient` & fake service tanpa jaringan asli):
   ```bash
   flutter analyze
   flutter test
   ```
4. Build APK release *(memerlukan `android/key.properties` dan keystore `.jks` lokal yang tidak di-commit ke repositori)*:
   ```bash
   flutter build apk --release
   ```
