import '../../../../core/storage/local_file_storage.dart';
import '../models/alamat_model.dart';

/// Service CRUD penyimpanan internal untuk daftar alamat pengantaran
/// menggunakan `path_provider` + `File` JSON (`myummy_alamat.json`).
class AlamatFileService {
  static const String fileName = 'myummy_alamat.json';

  static Future<String> getFilePath() =>
      LocalFileStorage.getFilePath(fileName);

  /// READ: Membaca seluruh daftar alamat dari file JSON internal.
  static Future<List<AlamatModel>> getAllAlamat() async {
    final rawList = await LocalFileStorage.readJsonList(fileName);
    return rawList.map(AlamatModel.fromJson).toList();
  }

  static Future<void> _saveAll(List<AlamatModel> list) async {
    await LocalFileStorage.writeJsonList(
      fileName,
      list.map((e) => e.toJson()).toList(),
    );
  }

  /// CREATE: Menambahkan alamat baru ke file JSON internal.
  static Future<List<AlamatModel>> createAlamat(AlamatModel alamat) async {
    final current = await getAllAlamat();
    final shouldBePrimary = alamat.isUtama || current.isEmpty;

    final updated = shouldBePrimary
        ? current.map((item) => item.copyWith(isUtama: false)).toList()
        : List<AlamatModel>.from(current);

    updated.insert(0, alamat.copyWith(isUtama: shouldBePrimary));
    await _saveAll(updated);
    return updated;
  }

  /// UPDATE: Mengubah data alamat berdasarkan [alamat.id] pada file JSON internal.
  static Future<List<AlamatModel>> updateAlamat(AlamatModel alamat) async {
    final current = await getAllAlamat();
    final updated = current.map((item) {
      if (item.id == alamat.id) {
        return alamat;
      }
      return alamat.isUtama ? item.copyWith(isUtama: false) : item;
    }).toList();

    // Pastikan tetap ada satu alamat utama jika daftar tidak kosong.
    if (updated.isNotEmpty && !updated.any((e) => e.isUtama)) {
      updated[0] = updated[0].copyWith(isUtama: true);
    }

    await _saveAll(updated);
    return updated;
  }

  /// UPDATE (khusus): Menjadikan salah satu alamat sebagai alamat utama.
  static Future<List<AlamatModel>> setAlamatUtama(String id) async {
    final current = await getAllAlamat();
    final updated = current
        .map((item) => item.copyWith(isUtama: item.id == id))
        .toList();
    await _saveAll(updated);
    return updated;
  }

  /// DELETE: Menghapus alamat berdasarkan [id] dari file JSON internal.
  static Future<List<AlamatModel>> deleteAlamat(String id) async {
    final current = await getAllAlamat();
    final updated = current.where((item) => item.id != id).toList();

    if (updated.isNotEmpty && !updated.any((e) => e.isUtama)) {
      updated[0] = updated[0].copyWith(isUtama: true);
    }

    await _saveAll(updated);
    return updated;
  }

  /// Mengambil alamat utama atau alamat pertama jika tersedia.
  static Future<AlamatModel?> getPrimaryAlamat() async {
    final list = await getAllAlamat();
    if (list.isEmpty) return null;
    for (final item in list) {
      if (item.isUtama) return item;
    }
    return list.first;
  }
}
