import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart'; // Package share
import 'package:shared_preferences/shared_preferences.dart'; // Package session
import '../db/db_helper.dart';
import '../models/barang.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Default data profil
  String _namaToko = "GudangKu";
  String _alamatToko = "Jl. Raya Gudang No. 123, Jakarta";
  String _noTelp = "0812-3456-7890";

  @override
  void initState() {
    super.initState();
    _loadProfileData(); // Load data profil saat inisialisasi
  }

  // Load data profil
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaToko = prefs.getString('nama_toko') ?? "GudangKu";
      _alamatToko = prefs.getString('alamat_toko') ?? "Jl. Raya Gudang No. 123";
      _noTelp = prefs.getString('no_telp') ?? "0812-3456-7890";
    });
  }

  // Save data profil
  Future<void> _saveProfileData(String nama, String alamat, String telp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nama_toko', nama);
    await prefs.setString('alamat_toko', alamat);
    await prefs.setString('no_telp', telp);

    setState(() {
      _namaToko = nama;
      _alamatToko = alamat;
      _noTelp = telp;
    });
  }

  // Edit Profil Dialog
  void _showEditDialog() {
    final nameController = TextEditingController(text: _namaToko);
    final addressController = TextEditingController(text: _alamatToko);
    final phoneController = TextEditingController(text: _noTelp);
    final formKey = GlobalKey<FormState>(); // Form Key untuk validasi

    showDialog(
      context: context,
      barrierDismissible: false, // Harus tekan tombol untuk tutup
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9, // 90% lebar layar
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // === ICON & JUDUL DIALOG ===
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      size: 40,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "Edit Informasi Toko",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Perbarui identitas tokomu agar terlihat profesional di laporan.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 24),

                  // Inoout Nama Toko
                  TextFormField(
                    controller: nameController,
                    decoration: _modernInputDecoration(
                      "Nama Toko",
                      Icons.store,
                    ),
                    validator: (value) =>
                        value!.isEmpty ? "Nama toko tidak boleh kosong" : null,
                  ),
                  const SizedBox(height: 16),

                  // Input Alamat 
                  TextFormField(
                    controller: addressController,
                    decoration: _modernInputDecoration(
                      "Alamat Lengkap",
                      Icons.map,
                    ),
                    maxLines: 3,
                    minLines: 1,
                    validator: (value) =>
                        value!.isEmpty ? "Alamat wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Input Telepon 
                  TextFormField(
                    controller: phoneController,
                    decoration: _modernInputDecoration(
                      "No. WhatsApp / Telp",
                      Icons.phone,
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value!.isEmpty ? "Nomor telepon wajib diisi" : null,
                  ),
                  const SizedBox(height: 24),

                  // Save & Cancel Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Batal",
                            style: TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Validasi form sebelum simpan
                            if (formKey.currentState!.validate()) {
                              _saveProfileData(
                                nameController.text,
                                addressController.text,
                                phoneController.text,
                              );
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    "✨ Profil Toko Berhasil Disimpan!",
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Colors.green.shade600,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: const Text("Simpan"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper: Style Input
  InputDecoration _modernInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600]),
      prefixIcon: Icon(icon, color: Colors.blueAccent, size: 22),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
    );
  }

  // Helper: Format Rupiah
  String _formatRupiah(int number) {
    String priceStr = number.toString();
    String result = '';
    int count = 0;
    for (int i = priceStr.length - 1; i >= 0; i--) {
      result = priceStr[i] + result;
      count++;
      if (count % 3 == 0 && i != 0) result = '.$result';
    }
    return 'Rp $result';
  }

  // === Share Laporan Internal ===
  Future<void> _shareLaporanInternal() async {
    final List<Barang> allBarang = await DatabaseHelper.instance
        .readAllBarang();
    if (allBarang.isEmpty) return _showEmptyMsg();

    int totalAset = 0;
    int totalPcs = 0;

    StringBuffer laporan = StringBuffer();

    // Header Laporan
    laporan.writeln("📊 *LAPORAN INTERNAL GUDANG*");
    laporan.writeln("🏪 Toko: $_namaToko");
    laporan.writeln("📅 ${DateTime.now().toString().substring(0, 16)}");
    laporan.writeln("--------------------------------");

    // Detail Barang
    for (var i = 0; i < allBarang.length; i++) {
      final item = allBarang[i];
      final totalHargaItem = item.harga * item.stok;
      totalAset += totalHargaItem;
      totalPcs += item.stok;

      laporan.writeln("${i + 1}. *${item.nama}*");
      laporan.writeln("   📦 Stok: ${item.stok}");
      laporan.writeln("   💵 Aset: ${_formatRupiah(totalHargaItem)}");
      laporan.writeln("");
    }

    // Footer Laporan
    laporan.writeln("--------------------------------");
    laporan.writeln("📈 *TOTAL ASET: ${_formatRupiah(totalAset)}*");
    laporan.writeln("📦 Total Fisik: $totalPcs pcs");
    laporan.writeln("--------------------------------");

    // Bagikan laporan
    Share.share(laporan.toString());
  }

  // === Share Katalog Pelanggan ===
  Future<void> _shareKatalogPelanggan() async {
    final List<Barang> allBarang = await DatabaseHelper.instance
        .readAllBarang();
    if (allBarang.isEmpty) return _showEmptyMsg();

    StringBuffer katalog = StringBuffer();

    // Header Katalog
    katalog.writeln("✨ *KATALOG PRODUK $_namaToko* ✨");
    katalog.writeln("📍 $_alamatToko");
    katalog.writeln("📞 Order: $_noTelp");
    katalog.writeln("--------------------------------");
    katalog.writeln("");

    // Daftar Barang
    for (var item in allBarang) {
      katalog.writeln("🏷️ *${item.nama}*");
      katalog.writeln("   Harga: ${_formatRupiah(item.harga)}");
      katalog.writeln("   Stok: ${item.stok > 0 ? '✅ Ready' : '❌ Habis'}");
      katalog.writeln("");
    }

    // Footer Katalog
    katalog.writeln("--------------------------------");
    katalog.writeln("Terima kasih sudah berbelanja! 🙏");

    // Bagikan katalog
    Share.share(katalog.toString());
  }

  // Pesan Data Kosong
  void _showEmptyMsg() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Belum ada data barang.")));
  }

  // === Logout Function ===
  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Yakin ingin keluar aplikasi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === PROFILE HEADER ===
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.blueAccent,
                    child: Icon(
                      Icons.store_mall_directory,
                      size: 35,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 15),

                  // Kolom Teks
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _namaToko,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _alamatToko,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _noTelp,
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Edit Button
                  IconButton(
                    onPressed: _showEditDialog, // Panggil dialog edit
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Colors.blueAccent,
                    ),
                    tooltip: "Edit Profil",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 
            const Text(
              "Menu Kelola",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),

            // === Katalog Pelanggan ===
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.blue.shade100),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.blueAccent,
                  ),
                ),
                title: const Text(
                  "Katalog Pelanggan",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("Bagikan daftar harga ke klien"),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _shareKatalogPelanggan,
              ),
            ),

            const SizedBox(height: 12),

            // === Laporan Internal ===
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Colors.orange,
                  ),
                ),
                title: const Text(
                  "Laporan Stok Opname",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text("Laporan aset untuk Owner (Internal)"),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _shareLaporanInternal,
              ),
            ),

            const SizedBox(height: 40),

            // === Logout Button ===
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Logout",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
