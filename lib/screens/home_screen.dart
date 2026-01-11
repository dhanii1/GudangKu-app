import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/barang.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'form_barang.dart';
import 'detail_barang_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Varibel untuk Bottom Navigation
  int _selectedIndex = 0;

  // Variabel untuk toggle List/Grid
  bool _isGrid = false;

  // Variabel Data Barang
  List<Barang> _allBarang = [];
  List<Barang> _filteredBarang = [];
  bool _isLoading = false;

  // Variabel Dashboard
  int _totalAset = 0;
  int _barangMenipis = 0;
  final String _namaToko = "GudangKu";

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshBarang();
  }

  // Refresh Data Barang dari Database
  Future _refreshBarang() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.readAllBarang();

    // Hitung total aset dan barang menipis
    int tempAset = 0;
    int tempMenipis = 0;
    for (var item in data) {
      tempAset += (item.harga * item.stok);
      if (item.stok < 5) tempMenipis++;
    }

    setState(() {
      _allBarang = data;
      _filteredBarang = data;
      _totalAset = tempAset;
      _barangMenipis = tempMenipis;
      _isLoading = false;
    });
  }

  void _runFilter(String keyword) {
    List<Barang> results = [];
    if (keyword.isEmpty) {
      results = _allBarang;
    } else {
      results = _allBarang
          .where(
            (item) => item.nama.toLowerCase().contains(keyword.toLowerCase()),
          )
          .toList();
    }
    setState(() {
      _filteredBarang = results;
    });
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

  Future<void> _bukaForm({Barang? barang}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormBarangScreen(barang: barang)),
    );
    if (result == true) _refreshBarang();
  }

  // Modal Input Stok Masuk/Keluar
  void _showInputStok(Barang barang, {required bool isMasuk}) {
    final qtyController = TextEditingController();
    String label = isMasuk ? "Tambah Stok" : "Kurangi Stok";
    Color colorTheme = isMasuk ? Colors.green : Colors.red;
    IconData iconData = isMasuk ? Icons.add_circle : Icons.remove_circle;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(iconData, color: colorTheme, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorTheme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Barang: ${barang.nama}",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: "Masukkan Jumlah",
                  hintText: "Contoh: 10",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorTheme,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "SIMPAN",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  onPressed: () async {
                    if (qtyController.text.isEmpty) return;
                    int input = int.parse(qtyController.text);

                    if (!isMasuk && input > barang.stok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Stok tidak cukup!"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    int newStok = isMasuk
                        ? barang.stok + input
                        : barang.stok - input;

                    await _updateStokDatabase(
                      barang,
                      newStok,
                      isMasuk: isMasuk,
                      jumlahBerubah: input,
                    );

                    if (!mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Update Stok di Database dan Riwayat
  Future<void> _updateStokDatabase(
    Barang barang,
    int newStok, {
    required bool isMasuk,
    required int jumlahBerubah,
  }) async {
    final updatedBarang = barang.copy(stok: newStok);
    await DatabaseHelper.instance.update(updatedBarang);

    String tipe = isMasuk ? "Masuk" : "Keluar";
    await DatabaseHelper.instance.addRiwayat(barang.nama, jumlahBerubah, tipe);

    _refreshBarang();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Stok ${barang.nama} berhasil diupdate."),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // === HALAMAN STOK BARANG ===
  Widget _buildStokPage() {
    return Column(
      children: [
        // Header Info & Search Bar
        Container(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 25),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1565C0),
                Colors.blueAccent,
                Colors.lightBlueAccent,
              ],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Icon dan Nama Toko
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    radius: 24,
                    child: const Icon(
                      Icons.store,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hai, $_namaToko!",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          "Kelola stokmu hari ini",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: _runFilter,
                style: const TextStyle(color: Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Cari barang...',
                  hintStyle: const TextStyle(color: Colors.grey),
                  fillColor: Colors.white,
                  filled: true,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.blueAccent,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 0,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Dashboard Aset & Barang Menipis
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Total Aset",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatRupiah(_totalAset),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.orange,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "Perlu Restock",
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "$_barangMenipis Barang",
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Daftar Stok & Tombol Toggle List/Grid
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Daftar Stok",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              // Tombol Toggle List/Grid
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.list_alt,
                        color: !_isGrid ? Colors.blueAccent : Colors.grey,
                      ),
                      tooltip: "Tampilan List",
                      onPressed: () {
                        if (_isGrid) setState(() => _isGrid = false);
                      },
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.grid_view,
                        color: _isGrid ? Colors.blueAccent : Colors.grey,
                      ),
                      tooltip: "Tampilan Grid",
                      onPressed: () {
                        if (!_isGrid) setState(() => _isGrid = true);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // === DAFTAR BARANG ===
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredBarang.isEmpty
              ? const Center(child: Text("Data tidak ditemukan"))
              : _isGrid
              // TAMPILAN GRID VIEW
              ? GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 columns
                    childAspectRatio: 0.80,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _filteredBarang.length,
                  itemBuilder: (context, index) {
                    return _buildGridCard(_filteredBarang[index]);
                  },
                )
              // TAMPILAN LIST VIEW
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 16),
                  itemCount: _filteredBarang.length,
                  itemBuilder: (context, index) {
                    return _buildListCard(_filteredBarang[index]);
                  },
                ),
        ),
      ],
    );
  }

  // === CARD LIST VIEW ===
  Widget _buildListCard(Barang barang) {
    final isLowStock = barang.stok < 5;
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            InkWell(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailBarangScreen(barang: barang),
                  ),
                );
                if (result == true) _refreshBarang();
              },
              child: Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          barang.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatRupiah(barang.harga),
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isLowStock ? Colors.red[50] : Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isLowStock ? "Stok Menipis" : "Stok Aman",
                    style: TextStyle(
                      color: isLowStock ? Colors.red : Colors.green[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () => _showInputStok(barang, isMasuk: false),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.red.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.remove,
                          color: Colors.red,
                          size: 18,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        "${barang.stok}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isLowStock ? Colors.red : Colors.black87,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _showInputStok(barang, isMasuk: true),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.green.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.green,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // === CARD GRID VIEW ===
  Widget _buildGridCard(Barang barang) {
    final isLowStock = barang.stok < 5;
    final stockColor = isLowStock ? Colors.red : Colors.green[700];

    return Card(
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailBarangScreen(barang: barang),
            ),
          );
          if (result == true) _refreshBarang();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gambar/Icon Barang
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.inventory_2_outlined,
                        size: 45,
                        color: Colors.blue[300],
                      ),
                    ),
                    // Label Menipis
                    if (isLowStock)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Text(
                            "Menipis!",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Nama & Harga Barang
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barang.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatRupiah(barang.harga),
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Stok & Tombol Tambah/Kurang Stok
            Container(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Tombol Kurang (-)
                    InkWell(
                      onTap: () => _showInputStok(barang, isMasuk: false),
                      child: Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red[300],
                        size: 26,
                      ),
                    ),
                    // Jumlah Stok
                    Text(
                      "${barang.stok}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: stockColor,
                      ),
                    ),
                    // Tombol Tambah (+)
                    InkWell(
                      onTap: () => _showInputStok(barang, isMasuk: true),
                      child: Icon(
                        Icons.add_circle_outline,
                        color: Colors.green[300],
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildStokPage(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _selectedIndex == 0
          ? null
          : AppBar(
              title: Text(_selectedIndex == 1 ? "Riwayat" : "Profil"),
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              automaticallyImplyLeading: false,
              elevation: 0,
            ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.blueAccent,
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () => _bukaForm(),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
