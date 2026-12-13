/// Model data alamat pengiriman yang disimpan secara internal sebagai JSON.
class AlamatModel {
  final String id;
  final String label;
  final String penerima;
  final String telepon;
  final String alamatLengkap;
  final String catatan;
  final bool isUtama;

  const AlamatModel({
    required this.id,
    required this.label,
    required this.penerima,
    required this.telepon,
    required this.alamatLengkap,
    this.catatan = '',
    this.isUtama = false,
  });

  AlamatModel copyWith({
    String? id,
    String? label,
    String? penerima,
    String? telepon,
    String? alamatLengkap,
    String? catatan,
    bool? isUtama,
  }) {
    return AlamatModel(
      id: id ?? this.id,
      label: label ?? this.label,
      penerima: penerima ?? this.penerima,
      telepon: telepon ?? this.telepon,
      alamatLengkap: alamatLengkap ?? this.alamatLengkap,
      catatan: catatan ?? this.catatan,
      isUtama: isUtama ?? this.isUtama,
    );
  }

  factory AlamatModel.fromJson(Map<String, dynamic> json) {
    return AlamatModel(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      penerima: json['penerima']?.toString() ?? '',
      telepon: json['telepon']?.toString() ?? '',
      alamatLengkap: json['alamatLengkap']?.toString() ?? '',
      catatan: json['catatan']?.toString() ?? '',
      isUtama: json['isUtama'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'penerima': penerima,
      'telepon': telepon,
      'alamatLengkap': alamatLengkap,
      'catatan': catatan,
      'isUtama': isUtama,
    };
  }
}
