import 'package:cloud_firestore/cloud_firestore.dart';

class MenuFirestoreService {
  final CollectionReference menuCollection =
      FirebaseFirestore.instance.collection('menu');

  // CREATE: Menambahkan data menu
  Future<void> tambahMenu({
    required String namaMenu,
    required String deskripsi,
    required String foto,
    required String status,
  }) async {
    await menuCollection.add({
      'nama_menu': namaMenu,
      'deskripsi': deskripsi,
      'foto': foto,
      'status': status,
    });
  }

  // READ: Mengambil seluruh data menu
  Stream<QuerySnapshot> ambilMenu() {
    return menuCollection.snapshots();
  }

  // UPDATE: Mengubah data menu
  Future<void> ubahMenu({
    required String id,
    required String namaMenu,
    required String deskripsi,
    required String foto,
    required String status,
  }) async {
    await menuCollection.doc(id).update({
      'nama_menu': namaMenu,
      'deskripsi': deskripsi,
      'foto': foto,
      'status': status,
    });
  }

  // DELETE: Menghapus data menu
  Future<void> hapusMenu(String id) async {
    await menuCollection.doc(id).delete();
  }
}