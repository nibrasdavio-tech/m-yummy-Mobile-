
class PesananData {
  static bool adaPesanan = false;

  static String namaPaket = 'Paket Mingguan';
  static String hariPengantaran = '';
  static String waktuPengantaran = '';
  static String alamatPengantaran = '';
  static String metodePembayaran = '';

  // Menyimpan jadwal beserta nama menu setiap hari.
  static List<Map<String, String>> jadwalPengantaran = [];

  // Menyimpan menu tambahan yang dipilih.
  static List<Map<String, dynamic>> menuTambahan = [];

  static int totalPembayaran = 250000;

  static String status = 'Menunggu Konfirmasi';

  // Menyimpan seluruh data pesanan.
  static void simpanPesanan({
    required String nama,
    required String hari,
    required String waktu,
    required String alamat,
    required String metode,
    required List<Map<String, dynamic>> tambahan,
    required int total,
  }) {
    namaPaket = nama;
    hariPengantaran = hari;
    waktuPengantaran = waktu;
    alamatPengantaran = alamat;
    metodePembayaran = metode;

    // Salin jadwal, termasuk nama menu makan 1 dan makan 2.
    jadwalPengantaran = jadwalPengantaran.map((item) {
      return Map<String, String>.from(item);
    }).toList();

    // Salin daftar menu tambahan.
    menuTambahan = tambahan.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();

    totalPembayaran = total;
    status = 'Menunggu Konfirmasi';
    adaPesanan = true;
  }
}
