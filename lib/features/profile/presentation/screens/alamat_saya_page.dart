import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/alamat_model.dart';
import '../../data/services/alamat_file_service.dart';

/// Halaman CRUD Alamat Pengantaran dengan penyimpanan data internal
/// menggunakan `path_provider` + `File` JSON (`myummy_alamat.json`).
class AlamatSayaPage extends StatefulWidget {
  const AlamatSayaPage({super.key});

  @override
  State<AlamatSayaPage> createState() => _AlamatSayaPageState();
}

class _AlamatSayaPageState extends State<AlamatSayaPage> {
  List<AlamatModel> _alamatList = [];
  bool _isLoading = true;
  String _filePath = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// READ: Memuat daftar alamat dan lokasi file JSON internal dari perangkat.
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        AlamatFileService.getAllAlamat(),
        AlamatFileService.getFilePath(),
      ]);
      if (!mounted) return;
      setState(() {
        _alamatList = results[0] as List<AlamatModel>;
        _filePath = results[1] as String;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  /// CREATE / UPDATE: Membuka form modal untuk menambah atau mengubah alamat.
  Future<void> _openForm({AlamatModel? existing}) async {
    final isEdit = existing != null;
    final updated = await showModalBottomSheet<List<AlamatModel>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AlamatFormSheet(
        existing: existing,
        defaultIsUtama: existing?.isUtama ?? _alamatList.isEmpty,
      ),
    );

    if (updated == null || !mounted) return;
    setState(() => _alamatList = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEdit
              ? 'Alamat berhasil diperbarui di file lokal.'
              : 'Alamat baru berhasil disimpan ke file lokal.',
        ),
      ),
    );
  }

  /// DELETE: Konfirmasi & hapus alamat dari file JSON internal.
  Future<void> _confirmDelete(AlamatModel alamat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Alamat'),
        content: Text(
          'Apakah kamu yakin ingin menghapus alamat "${alamat.label}"?',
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
      ),
    );

    if (confirmed != true) return;
    final updated = await AlamatFileService.deleteAlamat(alamat.id);
    if (!mounted) return;
    setState(() => _alamatList = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alamat berhasil dihapus dari file lokal.')),
    );
  }

  Future<void> _setAsPrimary(AlamatModel alamat) async {
    final updated = await AlamatFileService.setAlamatUtama(alamat.id);
    if (!mounted) return;
    setState(() => _alamatList = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${alamat.label} dijadikan alamat utama.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
        ),
        title: const Text(
          'Alamat Saya',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_filePath.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF4FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD0DEFF)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.folder_outlined,
                            size: 18,
                            color: AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Penyimpanan Internal (path_provider + File):\n$_filePath',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: _alamatList.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_off_outlined,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Belum ada alamat tersimpan',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tambahkan alamat pengantaran kateringmu agar tersimpan permanen di perangkat.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ElevatedButton.icon(
                                    onPressed: () => _openForm(),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Tambah Alamat Pertama'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryBlue,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                            itemCount: _alamatList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = _alamatList[index];
                              return _buildAlamatCard(item);
                            },
                          ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Tambah Alamat'),
      ),
    );
  }

  Widget _buildAlamatCard(AlamatModel item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isUtama
              ? AppColors.primaryBlue
              : const Color(0xFFE2E8F0),
          width: item.isUtama ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7ECFF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              if (item.isUtama) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Utama',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                tooltip: 'Ubah alamat',
                onPressed: () => _openForm(existing: item),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
              ),
              IconButton(
                tooltip: 'Hapus alamat',
                onPressed: () => _confirmDelete(item),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${item.penerima} • ${item.telepon}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.alamatLengkap,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (item.catatan.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Catatan: ${item.catatan}',
              style: const TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: Colors.blueGrey,
              ),
            ),
          ],
          if (!item.isUtama) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _setAsPrimary(item),
                child: const Text('Jadikan Alamat Utama'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlamatFormSheet extends StatefulWidget {
  final AlamatModel? existing;
  final bool defaultIsUtama;

  const _AlamatFormSheet({
    required this.existing,
    required this.defaultIsUtama,
  });

  @override
  State<_AlamatFormSheet> createState() => _AlamatFormSheetState();
}

class _AlamatFormSheetState extends State<_AlamatFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _penerimaController;
  late final TextEditingController _teleponController;
  late final TextEditingController _alamatController;
  late final TextEditingController _catatanController;
  late bool _isUtama;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(
      text: widget.existing?.label ?? 'Kos',
    );
    _penerimaController = TextEditingController(
      text: widget.existing?.penerima ?? '',
    );
    _teleponController = TextEditingController(
      text: widget.existing?.telepon ?? '',
    );
    _alamatController = TextEditingController(
      text: widget.existing?.alamatLengkap ?? '',
    );
    _catatanController = TextEditingController(
      text: widget.existing?.catatan ?? '',
    );
    _isUtama = widget.defaultIsUtama;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _penerimaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final isEdit = widget.existing != null;
    final model = AlamatModel(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      label: _labelController.text.trim(),
      penerima: _penerimaController.text.trim(),
      telepon: _teleponController.text.trim(),
      alamatLengkap: _alamatController.text.trim(),
      catatan: _catatanController.text.trim(),
      isUtama: _isUtama,
    );

    final updated = isEdit
        ? await AlamatFileService.updateAlamat(model)
        : await AlamatFileService.createAlamat(model);

    if (!mounted) return;
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEdit ? 'Ubah Alamat' : 'Tambah Alamat Baru',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _labelController,
                decoration: const InputDecoration(
                  labelText: 'Label Alamat (misal: Kos, Rumah, Kantor)',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Label wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _penerimaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Penerima',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama penerima wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nomor telepon wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _alamatController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Alamat lengkap wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _catatanController,
                decoration: const InputDecoration(
                  labelText: 'Catatan Pengantaran (opsional)',
                  hintText: 'Contoh: Titip di meja resepsionis kos',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _isUtama,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primaryBlue,
                title: const Text(
                  'Jadikan sebagai alamat utama',
                  style: TextStyle(fontSize: 13),
                ),
                onChanged: (value) {
                  setState(() => _isUtama = value ?? false);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submit,
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Alamat',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
