import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m_yummy/core/storage/local_file_storage.dart';
import 'package:m_yummy/features/chat/data/models/chat_message.dart';
import 'package:m_yummy/features/chat/data/services/chat_file_service.dart';
import 'package:m_yummy/features/profile/data/models/alamat_model.dart';
import 'package:m_yummy/features/profile/data/models/user_profile_model.dart';
import 'package:m_yummy/features/profile/data/services/alamat_file_service.dart';
import 'package:m_yummy/features/profile/data/services/profile_file_service.dart';
import 'package:m_yummy/features/profile/presentation/screens/alamat_saya_page.dart';
import 'package:m_yummy/pesanan_data.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('myummy_storage_test_');
    LocalFileStorage.directoryOverride = tempDir;
  });

  tearDown(() async {
    LocalFileStorage.directoryOverride = null;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('AlamatFileService performs Create, Read, Update, Delete on File',
      () async {
    // READ awal kosong
    expect(await AlamatFileService.getAllAlamat(), isEmpty);

    // CREATE
    const item1 = AlamatModel(
      id: '1',
      label: 'Kos',
      penerima: 'Aya',
      telepon: '081234567890',
      alamatLengkap: 'Jl. Cikutra No. 10',
      catatan: 'Titip satpam',
    );
    await AlamatFileService.createAlamat(item1);

    final afterCreate = await AlamatFileService.getAllAlamat();
    expect(afterCreate.length, 1);
    expect(afterCreate.first.label, 'Kos');
    expect(afterCreate.first.isUtama, isTrue);

    // Pastikan file JSON benar-benar tertulis di disk
    final file = await LocalFileStorage.getFile(AlamatFileService.fileName);
    expect(await file.exists(), isTrue);

    // UPDATE
    await AlamatFileService.updateAlamat(
      item1.copyWith(label: 'Kantor', alamatLengkap: 'Jl. PHH Mustofa No. 23'),
    );
    final afterUpdate = await AlamatFileService.getAllAlamat();
    expect(afterUpdate.first.label, 'Kantor');
    expect(afterUpdate.first.alamatLengkap, 'Jl. PHH Mustofa No. 23');

    // DELETE
    await AlamatFileService.deleteAlamat('1');
    expect(await AlamatFileService.getAllAlamat(), isEmpty);
  });

  test('ProfileFileService persists and resets profile data in File', () async {
    final initial = await ProfileFileService.readProfile();
    expect(initial.nama, 'Aya');

    const updated = UserProfileModel(
      nama: 'Nibras',
      email: 'nibras@itenas.ac.id',
      telepon: '089912345678',
    );
    await ProfileFileService.saveProfile(updated);

    final reloaded = await ProfileFileService.readProfile();
    expect(reloaded.nama, 'Nibras');
    expect(reloaded.email, 'nibras@itenas.ac.id');

    final reset = await ProfileFileService.resetProfile();
    expect(reset.nama, 'Aya');
  });

  test('PesananData saves, loads, and deletes order JSON file', () async {
    PesananData.jadwalPengantaran = [
      {'hari': 'Senin, 01 Okt', 'makan1': '10.00 - 12.00', 'makan2': '16.00 - 18.00'},
    ];
    PesananData.simpanPesanan(
      nama: 'Paket Mingguan',
      hari: 'Senin - Jumat',
      waktu: '10.00 - 12.00',
      alamat: 'Jl. Cikutra No. 10',
      metode: 'Transfer Bank',
      tambahan: [
        {'nama': 'Ayam Katsu', 'jumlah': 1, 'harga': 28000},
      ],
      total: 278000,
    );

    // Beri jeda penulisan file async
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // Reset state memori, lalu load ulang dari file JSON
    PesananData.adaPesanan = false;
    PesananData.totalPembayaran = 0;

    await PesananData.loadFromFile();
    expect(PesananData.adaPesanan, isTrue);
    expect(PesananData.totalPembayaran, 278000);
    expect(PesananData.alamatPengantaran, 'Jl. Cikutra No. 10');
    expect(PesananData.metodePembayaran, 'Transfer Bank');
    expect(PesananData.menuTambahan.length, 1);

    await PesananData.hapusPesanan();
    expect(PesananData.adaPesanan, isFalse);
  });

  test('ChatFileService saves, reads, and clears chat messages', () async {
    const msg = ChatMessage(
      id: '101',
      text: 'Halo admin, titip di pos ya',
      time: '12.00',
      isSender: true,
    );
    await ChatFileService.saveMessages([msg]);

    final loaded = await ChatFileService.loadMessages();
    expect(loaded.length, 1);
    expect(loaded.first.text, 'Halo admin, titip di pos ya');

    await ChatFileService.clearMessages();
    expect(await ChatFileService.loadMessages(), isEmpty);
  });

  testWidgets('AlamatSayaPage supports Create, Read, Update, Delete in UI',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AlamatSayaPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada alamat tersimpan'), findsOneWidget);

    // CREATE via UI
    await tester.tap(find.text('Tambah Alamat Pertama'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Penerima'),
      'Budi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor Telepon'),
      '0811223344',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alamat Lengkap'),
      'Jl. Suci No. 5 Bandung',
    );
    await tester.ensureVisible(find.text('Simpan Alamat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Alamat'));
    await tester.pumpAndSettle();

    expect(find.text('Budi • 0811223344'), findsOneWidget);

    // UPDATE via UI
    await tester.tap(find.byTooltip('Ubah alamat'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Penerima'),
      'Budi Santoso',
    );
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso • 0811223344'), findsOneWidget);

    // DELETE via UI
    await tester.tap(find.byTooltip('Hapus alamat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada alamat tersimpan'), findsOneWidget);
  });
}
