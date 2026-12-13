
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/detail_paket/presentation/screens/detail_pesanan_page.dart';
import 'features/chat/presentation/screens/chat_admin_screen.dart';
import 'features/profile/data/models/user_profile_model.dart';
import 'features/profile/data/services/profile_file_service.dart';
import 'features/profile/presentation/screens/alamat_saya_page.dart';
import 'paket/detail_paket_mingguan_page.dart';
import 'pesanan_data.dart';
import 'screens/rating_page.dart';
import 'services/pesanan_firestore_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await PesananData.loadFromFile();
  } catch (_) {}

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const MyummyApp(),
    ),
  );
}

const Color primaryBlue = Color(0xFF1748D8);
const Color lightBlue = Color(0xFF7898D1);
const Color backgroundColor = Color(0xFFF8F9FC);

class MyummyApp extends StatelessWidget {
  const MyummyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      title: 'myummy',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {
        '/home-pesanan': (context) =>
            const HomePage(initialTab: 2),
      },
    );
  }
}

class FoodItem {
  final String name;
  final String price;
  final String rating;
  final String image;

  const FoodItem({
    required this.name,
    required this.price,
    required this.rating,
    required this.image,
  });
}

const List<FoodItem> bestSellers = [
  FoodItem(
    name: 'Ayam Teriyaki',
    price: 'Rp 25.000',
    rating: '4.8',
    image: 'assets/images/ayam_teriyaki.jpg',
  ),
  FoodItem(
    name: 'Beef Teriyaki',
    price: 'Rp 25.000',
    rating: '4.9',
    image: 'assets/images/beef_teriyaki.jpg',
  ),
  FoodItem(
    name: 'Ikan Asam Manis',
    price: 'Rp 25.000',
    rating: '4.7',
    image: 'assets/images/ikan_asam_manis.jpg',
  ),
];

class HomePage extends StatefulWidget {
  final int initialTab;

  const HomePage({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int selectedIndex;
  UserProfileModel _userProfile = UserProfileModel.defaultProfile;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialTab;
    _loadInternalStorageData();
  }

  Future<void> _loadInternalStorageData() async {
    try {
      final profile = await ProfileFileService.readProfile();
      await PesananData.loadFromFile();
      if (!mounted) return;
      setState(() {
        _userProfile = profile;
      });
    } catch (_) {}
  }

  final List<String> pageTitles = [
    'Home',
    'Paket',
    'Pesanan',
    'Profil',
  ];

  Widget _buildPackagePage() {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() => selectedIndex = 0);
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.orange,
                  ),
                ),
                const Text(
                  'Paket Catering',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  _packageCard(
                    title: 'Paket Mingguan',
                    subtitle: '10x makan (pilih menu)',
                    price: 'Rp 250.000',
                    image: 'assets/images/banner_makanan.jpg',
                    description:
                        'Paket catering mingguan dengan 10 kali makan. '
                        'Kamu bisa memilih menu sesuai selera.',
                  ),
                  const SizedBox(height: 16),
                  _packageCard(
                    title: 'Paket Bulanan',
                    subtitle: '40x makan (pilih menu)',
                    price: 'Rp 900.000',
                    image: 'assets/images/ikan_asam_manis.jpg',
                    description:
                        'Paket catering bulanan dengan 20 kali makan. '
                        'Cocok untuk kebutuhan makan yang lebih praktis.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _packageTab(String label) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF4969DF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _packageCard({
    required String title,
    required String subtitle,
    required String price,
    required String image,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFE7ECFF),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: 90,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 90,
                  height: 80,
                  color: Colors.white,
                  child: const Icon(
                    Icons.restaurant,
                    color: primaryBlue,
                    size: 35,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9),
                ),
                const SizedBox(height: 3),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 28,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (title == 'Paket Mingguan') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const DetailPaketMingguanPage(),
                          ),
                        );
                      } else {
                        _showCateringDetail(
                          title,
                          subtitle,
                          price,
                          image,
                          description,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4969DF),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    child: const Text(
                      'Lihat Detail',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCateringDetail(
    String title,
    String subtitle,
    String price,
    String image,
    String description,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    image,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 180,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.restaurant, size: 50),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(subtitle),
                const SizedBox(height: 10),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 18,
                    color: primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(description),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DetailPesananPage(),
                        ),
                      );
                    },
                    child: const Text('Pilih Paket'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: [
            _buildHome(),
            _buildPackagePage(),
            _buildPesananPage(),
            _buildProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildGreeting(),
          const SizedBox(height: 12),
          _buildBanner(),
          const SizedBox(height: 10),
          _buildSectionTitle(
            'Menu Best Seller',
            'Lihat Semua',
            () => _showAllMenus(),
          ),
          const SizedBox(height: 8),
          _buildBestSellerList(),
          const SizedBox(height: 18),
          _buildSectionTitle(
            'Paket Tersedia',
            'Lihat paket ›',
            () => setState(() => selectedIndex = 1),
          ),
          const SizedBox(height: 10),
          _buildPackageList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.orange,
            size: 25,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Chat dengan Admin',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChatAdminScreen(),
              ),
            );
          },
          icon: const Icon(
            Icons.chat_outlined,
            color: primaryBlue,
            size: 25,
          ),
        ),
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Belum ada notifikasi baru.'),
              ),
            );
          },
          icon: const Icon(
            Icons.notifications_active,
            color: Colors.amber,
            size: 25,
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "m'Yummy",
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w900,
            color: primaryBlue,
            letterSpacing: -1.5,
          ),
        ),
        const Text(
          'Makan enak, hidup produktif!',
          style: TextStyle(
            fontSize: 10,
            fontStyle: FontStyle.italic,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                'Halo, ${_userProfile.nama}👋🏻',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'Yuk pesan makanan favoritmu!',
          style: TextStyle(fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 78,
        width: double.infinity,
        child: Image.asset(
          'assets/images/banner_makanan.jpg',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFE6ECF8),
              alignment: Alignment.center,
              child: const Icon(
                Icons.restaurant,
                size: 42,
                color: primaryBlue,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    String action,
    VoidCallback onTap,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        InkWell(
          onTap: onTap,
          child: Text(
            action,
            style: const TextStyle(
              fontSize: 10,
              color: primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBestSellerList() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bestSellers.map((food) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _buildFoodCard(food),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFoodCard(FoodItem food) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _showFoodDetail(food),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    food.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.fastfood,
                          color: primaryBlue,
                          size: 30,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                food.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(
                    Icons.star,
                    size: 11,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    food.rating,
                    style: const TextStyle(fontSize: 9),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                food.price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackageList() {
    return Row(
      children: [
        Expanded(
          child: _buildPackageCard(
            'Paket',
            'Mingguan',
            Icons.restaurant,
            () => _showPackageDetail('Paket Mingguan'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildPackageCard(
            'Paket',
            'Bulanan',
            Icons.restaurant,
            () => _showPackageDetail('Paket Bulanan'),
          ),
        ),
      ],
    );
  }

  Widget _buildPackageCard(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 11,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: lightBlue,
                child: Icon(
                  icon,
                  size: 19,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 10),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    const icons = [
      Icons.home_rounded,
      Icons.shopping_bag_outlined,
      Icons.receipt_long_outlined,
      Icons.person_outline_rounded,
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(4, (index) {
              final isSelected = selectedIndex == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => selectedIndex = index);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icons[index],
                        size: 22,
                        color: isSelected
                            ? primaryBlue
                            : const Color(0xFF9DB5E8),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        pageTitles[index],
                        style: TextStyle(
                          fontSize: 9,
                          color: isSelected
                              ? primaryBlue
                              : const Color(0xFF9DB5E8),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // FORMAT RUPIAH
  String _formatRupiah(dynamic nominal) {
    final angka = nominal is num ? nominal.toInt() : 0;

    return 'Rp ${angka.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  // UPDATE: Mengubah alamat pengantaran pesanan di Firestore.
  Future<void> _ubahAlamat(
    String id,
    String alamatLama,
  ) async {
    final controller = TextEditingController(text: alamatLama);

    final alamatBaru = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ubah Alamat Pengantaran'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Alamat Pengantaran',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (alamatBaru == null) return;

    try {
      await PesananFirestoreService().ubahPesanan(
        id: id,
        data: {
          'alamat_pengantaran': alamatBaru,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil diperbarui.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pesanan: $e'),
        ),
      );
    }
  }

  // DELETE: Menghapus pesanan dari Firestore.
  Future<void> _hapusPesanan(String id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pesanan'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus pesanan ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await PesananFirestoreService().hapusPesanan(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dihapus.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pesanan: $e'),
        ),
      );
    }
  }

  // READ: Mengambil data pesanan dari Firestore.
  Widget _buildPesananPage() {
    if (Firebase.apps.isEmpty) {
      return _buildSimplePage(
        'Pesanan Saya',
        'Belum ada pesanan yang tersimpan.',
        Icons.receipt_long_rounded,
      );
    }

    final pesananService = PesananFirestoreService();

    return StreamBuilder<QuerySnapshot>(
      stream: pesananService.ambilPesanan(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Gagal mengambil data pesanan dari Firebase.',
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: primaryBlue,
            ),
          );
        }

        final dokumen = snapshot.data?.docs ?? [];

        if (dokumen.isEmpty) {
          return _buildSimplePage(
            'Pesanan Saya',
            'Belum ada pesanan yang tersimpan.',
            Icons.receipt_long_rounded,
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan Saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),

                ...dokumen.map((doc) {
                  final data =
                      doc.data() as Map<String, dynamic>;

                  final namaPaket =
                      data['nama_paket'] ??
                          'Paket tidak diketahui';
                  final status =
                      data['status'] ??
                          'Menunggu Konfirmasi';
                  final alamat =
                      data['alamat_pengantaran'] ?? '-';
                  final total =
                      data['total_pembayaran'] ?? 0;

                  final jadwal =
                      (data['jadwal_pengantaran']
                              as List<dynamic>?) ??
                          [];

                  final tambahan =
                      (data['menu_tambahan']
                              as List<dynamic>?) ??
                          [];

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7ECFF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFD2DCFF),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.restaurant,
                                color: primaryBlue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                namaPaket.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Status: $status',
                          style: const TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const Divider(height: 28),

                        const Text(
                          'Jadwal Pengantaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),

                        if (jadwal.isEmpty)
                          const Text('Jadwal belum tersedia.')
                        else
                          ...jadwal.map((item) {
                            final jadwalItem =
                                Map<String, dynamic>.from(
                              item as Map,
                            );

                            final hari =
                                jadwalItem['hari'] ?? '-';
                            final menu1 =
                                jadwalItem['menu1'] ??
                                    'Menu belum tersedia';
                            final menu2 =
                                jadwalItem['menu2'] ??
                                    'Menu belum tersedia';
                            final waktu1 =
                                jadwalItem['makan1'] ?? '-';
                            final waktu2 =
                                jadwalItem['makan2'] ?? '-';

                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hari.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    'Makan 1: $menu1',
                                    style: const TextStyle(
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    'Waktu: $waktu1',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    'Makan 2: $menu2',
                                    style: const TextStyle(
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    'Waktu: $waktu2',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        const Divider(height: 20),
                        const Text(
                          'Alamat Pengantaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          alamat.toString(),
                          style: const TextStyle(fontSize: 12),
                        ),
                        const Divider(height: 20),

                        const Text(
                          'Menu Tambahan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),

                        if (tambahan.isEmpty)
                          const Text(
                            'Tidak ada menu tambahan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          )
                        else
                          ...tambahan.map((item) {
                            final tambahanItem =
                                Map<String, dynamic>.from(
                              item as Map,
                            );

                            final nama =
                                tambahanItem['nama'] ?? '';
                            final jumlah =
                                tambahanItem['jumlah'] ?? 0;
                            final harga =
                                tambahanItem['harga'] ?? 0;

                            final subtotal =
                                (jumlah as num) * (harga as num);

                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '$nama ($jumlah porsi)',
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _formatRupiah(subtotal),
                                    style: const TextStyle(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _formatRupiah(total),
                              style: const TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Tombol UPDATE dan DELETE
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  _ubahAlamat(
                                    doc.id,
                                    alamat.toString(),
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit_outlined,
                                ),
                                label: const Text('Ubah'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: primaryBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _hapusPesanan(doc.id);
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                ),
                                label: const Text('Hapus'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const RatingPage(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.star_outline,
                              color: primaryBlue,
                            ),
                            label: const Text(
                              'Rating & Ulasan',
                              style: TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // HALAMAN PROFIL
  Widget _buildProfilePage() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() => selectedIndex = 0);
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.orange,
                  ),
                ),
                const Text(
                  'Profil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Color(0xFFE7ECFF),
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _userProfile.nama,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _userProfile.email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _userProfile.telepon,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
            const Divider(),

            _profileMenuItem(
              Icons.person_outline,
              'Informasi Pribadi',
              _showEditProfileDialog,
            ),

            _profileMenuItem(
              Icons.location_on_outlined,
              'Alamat Saya',
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AlamatSayaPage(),
                ),
              ),
            ),

            _profileMenuItem(
              Icons.payment_outlined,
              'Metode Pembayaran',
              () => _showProfileDialog(
                'Metode Pembayaran',
                'Pengaturan metode pembayaran.',
              ),
            ),

            _profileMenuItem(
              Icons.notifications_none,
              'Notifikasi',
              () => _showProfileDialog(
                'Notifikasi',
                'Pengaturan notifikasi.',
              ),
            ),

            _profileMenuItem(
              Icons.chat_outlined,
              'Chat dengan Admin',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChatAdminScreen(),
                  ),
                );
              },
            ),

            _profileMenuItem(
              Icons.star_outline,
              'Rating & Ulasan',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RatingPage(),
                  ),
                );
              },
            ),

            _profileMenuItem(
              Icons.info_outline,
              'Tentang Aplikasi',
              () => _showProfileDialog(
                'Tentang Aplikasi',
                "m'Yummy adalah aplikasi pemesanan catering "
                    'untuk membantu pengguna mendapatkan makanan '
                    'dengan lebih praktis.',
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: _confirmLogout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 43,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: Colors.black87),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final result = await showDialog<UserProfileModel>(
      context: context,
      builder: (_) => _EditProfileDialog(initialProfile: _userProfile),
    );

    if (result == null || !mounted) return;
    setState(() => _userProfile = result);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data profil diperbarui di file lokal.'),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() => selectedIndex = 0);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Simulasi logout selesai. Autentikasi belum terhubung.',
                  ),
                ),
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildSimplePage(
    String title,
    String description,
    IconData icon,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "m'ummy",
              style: TextStyle(
                color: primaryBlue,
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 24),
            Icon(icon, size: 65, color: lightBlue),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showFoodDetail(FoodItem food) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  food.image,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 50,
                          color: primaryBlue,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                food.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('⭐ ${food.rating}'),
              const SizedBox(height: 8),
              Text(
                food.price,
                style: const TextStyle(
                  fontSize: 18,
                  color: primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => selectedIndex = 2);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fitur pemesanan siap dihubungkan ke backend.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Pesan Sekarang'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPackageDetail(String packageName) {
    if (packageName == 'Paket Mingguan') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DetailPaketMingguanPage(),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(packageName),
        content: const Text(
          'Paket ini dapat digunakan untuk memilih '
          'menu makanan sesuai kebutuhanmu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => selectedIndex = 1);
            },
            child: const Text('Lihat Paket'),
          ),
        ],
      ),
    );
  }

  void _showAllMenus() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: 380,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Semua Menu Favorit',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...bestSellers.map(
              (food) => ListTile(
                leading: const Icon(
                  Icons.restaurant_menu,
                  color: primaryBlue,
                ),
                title: Text(food.name),
                subtitle: Text(food.price),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  _showFoodDetail(food);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfileModel initialProfile;

  const _EditProfileDialog({required this.initialProfile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _teleponController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.initialProfile.nama);
    _emailController = TextEditingController(text: widget.initialProfile.email);
    _teleponController = TextEditingController(
      text: widget.initialProfile.telepon,
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Informasi Pribadi'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama wajib diisi'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Email wajib diisi'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _teleponController,
                decoration: const InputDecoration(labelText: 'Nomor Telepon'),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nomor telepon wajib diisi'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final reset = await ProfileFileService.resetProfile();
            if (!context.mounted) return;
            Navigator.pop(context, reset);
          },
          child: const Text('Reset', style: TextStyle(color: Colors.red)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final updated = UserProfileModel(
              nama: _namaController.text.trim(),
              email: _emailController.text.trim(),
              telepon: _teleponController.text.trim(),
            );
            await ProfileFileService.saveProfile(updated);
            if (!context.mounted) return;
            Navigator.pop(context, updated);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
