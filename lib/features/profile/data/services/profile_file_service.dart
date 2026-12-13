import '../../../../core/storage/local_file_storage.dart';
import '../models/user_profile_model.dart';

/// Service penyimpanan internal untuk data profil pengguna
/// menggunakan `path_provider` + `File` JSON (`myummy_profile.json`).
class ProfileFileService {
  static const String fileName = 'myummy_profile.json';

  static Future<String> getFilePath() =>
      LocalFileStorage.getFilePath(fileName);

  /// READ: Membaca profil pengguna dari file JSON internal.
  static Future<UserProfileModel> readProfile() async {
    final map = await LocalFileStorage.readJsonMap(fileName);
    if (map == null) return UserProfileModel.defaultProfile;
    return UserProfileModel.fromJson(map);
  }

  /// CREATE / UPDATE: Menyimpan pembaruan profil ke file JSON internal.
  static Future<void> saveProfile(UserProfileModel profile) async {
    await LocalFileStorage.writeJsonMap(fileName, profile.toJson());
  }

  /// DELETE: Menghapus file profil sehingga kembali ke data default.
  static Future<UserProfileModel> resetProfile() async {
    await LocalFileStorage.deleteFile(fileName);
    return UserProfileModel.defaultProfile;
  }
}
