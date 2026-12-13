/// Model data profil pengguna yang disimpan ke penyimpanan internal JSON.
class UserProfileModel {
  final String nama;
  final String email;
  final String telepon;

  const UserProfileModel({
    required this.nama,
    required this.email,
    required this.telepon,
  });

  static const UserProfileModel defaultProfile = UserProfileModel(
    nama: 'Aya',
    email: 'ayatam@gmail.com',
    telepon: '0812 3456 7890',
  );

  UserProfileModel copyWith({
    String? nama,
    String? email,
    String? telepon,
  }) {
    return UserProfileModel(
      nama: nama ?? this.nama,
      email: email ?? this.email,
      telepon: telepon ?? this.telepon,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      nama: json['nama']?.toString() ?? defaultProfile.nama,
      email: json['email']?.toString() ?? defaultProfile.email,
      telepon: json['telepon']?.toString() ?? defaultProfile.telepon,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'email': email,
      'telepon': telepon,
    };
  }
}
