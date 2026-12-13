import 'dart:async';
import 'core/storage/local_file_storage.dart';

class PesananData {
  static const String fileName = 'myummy_pesanan.json';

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

  /// Menyimpan state pesanan ke memori sekaligus ke file JSON internal.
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

    unawaited(_saveToFile());
  }

  /// UPDATE status pesanan dan simpan ke file JSON internal.
  static Future<void> updateStatus(String statusBaru) async {
    status = statusBaru;
    await _saveToFile();
  }

  /// DELETE: Menghapus pesanan aktif dari memori dan file JSON internal.
  static Future<void> hapusPesanan() async {
    adaPesanan = false;
    namaPaket = 'Paket Mingguan';
    hariPengantaran = '';
    waktuPengantaran = '';
    alamatPengantaran = '';
    metodePembayaran = '';
    jadwalPengantaran = [];
    menuTambahan = [];
    totalPembayaran = 250000;
    status = 'Menunggu Konfirmasi';
    await LocalFileStorage.deleteFile(fileName);
  }

  static Future<void> _saveToFile() async {
    await LocalFileStorage.writeJsonMap(fileName, {
      'adaPesanan': adaPesanan,
      'namaPaket': namaPaket,
      'hariPengantaran': hariPengantaran,
      'waktuPengantaran': waktuPengantaran,
      'alamatPengantaran': alamatPengantaran,
      'metodePembayaran': metodePembayaran,
      'jadwalPengantaran': jadwalPengantaran,
      'menuTambahan': menuTambahan,
      'totalPembayaran': totalPembayaran,
      'status': status,
    });
  }

  /// READ: Memuat pesanan tersimpan dari file JSON internal saat aplikasi dibuka.
  static Future<void> loadFromFile() async {
    final map = await LocalFileStorage.readJsonMap(fileName);
    if (map == null || map['adaPesanan'] != true) return;

    adaPesanan = true;
    namaPaket = map['namaPaket']?.toString() ?? 'Paket Mingguan';
    hariPengantaran = map['hariPengantaran']?.toString() ?? '';
    waktuPengantaran = map['waktuPengantaran']?.toString() ?? '';
    alamatPengantaran = map['alamatPengantaran']?.toString() ?? '';
    metodePembayaran = map['metodePembayaran']?.toString() ?? '';

    final rawJadwal = map['jadwalPengantaran'];
    if (rawJadwal is List) {
      jadwalPengantaran = rawJadwal
          .whereType<Map>()
          .map(
            (e) => e.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          )
          .toList();
    }

    final rawTambahan = map['menuTambahan'];
    if (rawTambahan is List) {
      menuTambahan = rawTambahan
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    totalPembayaran = int.tryParse(map['totalPembayaran'].toString()) ?? 250000;
    status = map['status']?.toString() ?? 'Menunggu Konfirmasi';
  }
}
