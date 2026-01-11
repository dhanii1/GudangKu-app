import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart'; // Package share
import '../db/db_helper.dart';
import '../models/barang.dart'; 
import 'form_barang.dart';

class DetailBarangScreen extends StatefulWidget {
  final Barang barang;

  const DetailBarangScreen({super.key, required this.barang});

  @override
  State<DetailBarangScreen> createState() => _DetailBarangScreenState();
}

class _DetailBarangScreenState extends State<DetailBarangScreen> {
  late Barang _barang;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _barang = widget.barang;
  }
  // Format Rupiah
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


  // === Fungsi Tampilkan Opsi Share ===
  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Opsi Berbagi Data",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              // Opsi 1: Sembunyikan Stok
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.visibility_off, color: Colors.grey),
                ),
                title: const Text(
                  "Sembunyikan Stok",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("Hanya tampilkan status (Ready/Habis)"),
                onTap: () {
                  Navigator.pop(context);
                  _shareProcess(showStock: false); // Mode Sembunyi
                },
              ),

              const Divider(),

              // Opsi 2: Tampilkan Stok 
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.visibility, color: Colors.blueAccent),
                ),
                title: const Text(
                  "Tampilkan Stok",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("Sertakan jumlah stok (Detail)"),
                onTap: () {
                  Navigator.pop(context);
                  _shareProcess(showStock: true);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareProcess({required bool showStock}) {
    List<String> listFitur = _barang.fitur
        .split('||')
        .where((e) => e.trim().isNotEmpty)
        .toList();

    StringBuffer konten = StringBuffer();

    // Judul
    konten.writeln("📦 *INFO BARANG*");
    konten.writeln("Nama: *${_barang.nama}*");
    konten.writeln("Harga: ${_formatRupiah(_barang.harga)}");

    // Stok
    if (showStock) {
      // Tampilkan Stok
      konten.writeln("Sisa Stok: *${_barang.stok} Unit*");
    } else {
      // Sembunyikan Stok
      String status = _barang.stok > 0 ? "✅ Ready Stok" : "❌ Stok Habis";
      konten.writeln("Status: $status");
    }

    konten.writeln("");

    // Deskripsi
    if (_barang.deskripsi.isNotEmpty) {
      konten.writeln("Keterangan:");
      konten.writeln(_barang.deskripsi);
      konten.writeln("");
    }

    // Spesifikasi
    if (listFitur.isNotEmpty) {
      konten.writeln("Spesifikasi:");
      for (var item in listFitur) {
        konten.writeln("- $item");
      }
    }

    Share.share(konten.toString());
  }

  // === Fungsi Hapus Barang ====
  Future<void> _deleteBarang() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text(
          "Anda yakin ingin menghapus '${_barang.nama}'? Data tidak bisa dikembalikan.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      await DatabaseHelper.instance.delete(_barang.id!);
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  // === Fungsi Edit Barang ===
  Future<void> _editBarang() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormBarangScreen(barang: _barang),
      ),
    );

    if (result == true) {
      final updatedBarang = await DatabaseHelper.instance.readBarang(
        _barang.id!,
      );
      setState(() {
        _barang = updatedBarang;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> listFitur = _barang.fitur
        .split('||')
        .where((e) => e.isNotEmpty)
        .toList();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, true);
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text("Detail Barang"),
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          actions: [
            // TOMBOL SHARE
            IconButton(
              onPressed: _showShareOptions,
              icon: const Icon(Icons.share, color: Colors.white),
              tooltip: "Bagikan",
            ),
          ],
        ),

        // === Body ===
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === Info Utama Barang ===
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.inventory_2,
                              size: 40,
                              color: Colors.blueAccent,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _barang.nama,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatRupiah(_barang.harga),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.blueAccent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.layers_outlined,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 5),
                                    // Menampilkan Stok
                                    Text(
                                      "Stok: ${_barang.stok} Unit",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // === Deskripsi & Spesifikasi ===
                    Container(
                      width: double.infinity,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Deskripsi",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _barang.deskripsi.isEmpty ? "-" : _barang.deskripsi,
                            style: TextStyle(
                              color: Colors.grey[800],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            "Spesifikasi",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (listFitur.isEmpty)
                            const Text(
                              "-",
                              style: TextStyle(color: Colors.grey),
                            ),
                          if (listFitur.isNotEmpty)
                            ...listFitur.map(
                              (fitur) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      size: 18,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(fitur)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

        // === Bottom Bar ===
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _editBarang,
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    label: const Text(
                      "Edit Data Barang",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _deleteBarang,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    label: const Text(
                      "Hapus Barang Ini",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
