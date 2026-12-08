/// Memformat nominal angka menjadi format Rupiah dengan pemisah titik ribuan.
String formatRupiah(int nominal) {
  final angka = nominal.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  return 'Rp$angka';
}
