
import 'package:flutter/material.dart';
import 'pembayaran.dart';
import 'pesanan_data.dart';

const biru = Color(0xFF2055D6);
const navy = Color.fromARGB(255, 2, 50, 155);
const latar = Color(0xFFF0F4FF);

class RingkasanPesanan extends StatelessWidget {
  const RingkasanPesanan({super.key});

  static const int hargaPaket = 250000;

  String formatRupiah(int nominal) {
    return 'Rp${nominal.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  int get totalTambahan {
    int total = 0;

    for (final item in PesananData.menuTambahan) {
      final harga = item['harga'] as int? ?? 0;
      final jumlah = item['jumlah'] as int? ?? 0;
      total += harga * jumlah;
    }

    return total;
  }

  Widget kartuJadwal(Map<String, String> jadwal) {
    final hari = jadwal['hari'] ?? '';
    final menu1 = jadwal['menu1'] ?? 'Menu belum tersedia';
    final menu2 = jadwal['menu2'] ?? 'Menu belum tersedia';
    final waktu1 = jadwal['makan1'] ?? '-';
    final waktu2 = jadwal['makan2'] ?? '-';

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 65,
              child: Text(
                hari.split(',').first,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const Text('•  '),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu1,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Makan 1 • $waktu1',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    menu2,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Makan 2 • $waktu2',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 22),
      ],
    );
  }

  Widget kartuTambahan() {
    final daftarTambahan = PesananData.menuTambahan;

    if (daftarTambahan.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE1E8F7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pesanan Tambahan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...daftarTambahan.map((item) {
            final nama = item['nama'] ?? '';
            final jumlah = item['jumlah'] as int? ?? 0;
            final harga = item['harga'] as int? ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$nama ($jumlah porsi)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    formatRupiah(harga * jumlah),
                    style: const TextStyle(
                      color: biru,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jadwal = PesananData.jadwalPengantaran;
    final totalHarga = hargaPaket + totalTambahan;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.orange,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Ringkasan Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Paket Dipilih',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // INFORMASI PAKET
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: latar,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE1E8F7),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 90,
                    height: 115,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE8D5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/paket_mingguan.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Paket Mingguan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Senin - Jumat',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '10 kali makan • 2 kali per hari',
                          style: TextStyle(fontSize: 12),
                        ),
                        const Divider(),
                        const Text(
                          'Harga paket',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatRupiah(hargaPaket),
                          style: const TextStyle(
                            color: biru,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // MENU DAN JADWAL
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE1E8F7),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Menu & Jadwal Pengantaran',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (jadwal.isEmpty)
                    const Text(
                      'Jadwal menu belum tersedia.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    )
                  else
                    ...jadwal.map(kartuJadwal),
                ],
              ),
            ),

            // MENU TAMBAHAN
            kartuTambahan(),

            // RINCIAN BIAYA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: latar,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE1E8F7),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Biaya',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Harga paket',
                        style: TextStyle(
                          color: Colors.blueGrey,
                        ),
                      ),
                      Text(
                        formatRupiah(hargaPaket),
                        style: const TextStyle(color: biru),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pesanan tambahan',
                        style: TextStyle(
                          color: Colors.blueGrey,
                        ),
                      ),
                      Text(
                        formatRupiah(totalTambahan),
                        style: const TextStyle(color: biru),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Harga',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        formatRupiah(totalHarga),
                        style: const TextStyle(
                          color: biru,
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // TOMBOL PEMBAYARAN
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Pembayaran(
                        totalPembayaran: totalHarga,
                        hariPengantaran:
                            PesananData.hariPengantaran,
                        waktuPengantaran:
                            PesananData.waktuPengantaran,
                        menuTambahan:
                            PesananData.menuTambahan,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF204FE0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.arrow_forward, size: 24),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            const Center(
              child: Text(
                '🔒 Pesanan akan dikonfirmasi sebelum pembayaran',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 11,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
