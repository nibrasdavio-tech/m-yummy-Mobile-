
import 'package:cloud_firestore/cloud_firestore.dart';

class PesananFirestoreService {
  final CollectionReference pesananCollection =
      FirebaseFirestore.instance.collection('pesanan');

  // CREATE: Menyimpan pesanan baru
  Future<String> tambahPesanan({
    required Map<String, dynamic> data,
  }) async {
    final doc = await pesananCollection.add({
      ...data,
      'tanggal_pesanan': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // READ: Mengambil seluruh pesanan
  Stream<QuerySnapshot> ambilPesanan() {
    return pesananCollection
        .orderBy('tanggal_pesanan', descending: true)
        .snapshots();
  }

  // UPDATE: Mengubah data pesanan
  Future<void> ubahPesanan({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    await pesananCollection.doc(id).update(data);
  }

  // DELETE: Menghapus pesanan
  Future<void> hapusPesanan(String id) async {
    await pesananCollection.doc(id).delete();
  }
}
