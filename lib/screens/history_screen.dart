import 'package:flutter/material.dart'; 
import 'package:share_plus/share_plus.dart'; // Package share
import '../db/db_helper.dart'; 

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _riwayatList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshRiwayat();
  }

  // Ambil data dari database
  Future<void> _refreshRiwayat() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllRiwayat();
    setState(() {
      _riwayatList = data;
      _isLoading = false;
    });
  }

  // Format Tanggal
  String _formatTanggal(String dateString) {
    try {
      DateTime dt = DateTime.parse(dateString);
      // Format: 10/01/2026 14:30
      return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString;
    }
  }

  // === Share Laporan Riwayat ===
  void _shareLaporanRiwayat() {
    if (_riwayatList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Belum ada data riwayat untuk dicetak.")),
      );
      return;
    }

    StringBuffer laporan = StringBuffer();

    // Header
    laporan.writeln("📜 *LAPORAN MUTASI STOK*");
    laporan.writeln(
      "📅 Tanggal Cetak: ${_formatTanggal(DateTime.now().toString())}",
    );
    laporan.writeln("--------------------------------");
    laporan.writeln("");

    // Isi Laporan
    for (var item in _riwayatList) {
      String tanggal = _formatTanggal(item['tanggal']);
      String nama = item['nama_barang'];
      String tipe = item['tipe']; // Masuk / Keluar
      int jumlah = item['jumlah'];

      // I
      String icon = tipe == 'Masuk' ? "⬇️ [IN]" : "⬆️ [OUT]";

      laporan.writeln("$tanggal");
      laporan.writeln("$icon $nama");
      laporan.writeln("Jml: $jumlah");
      laporan.writeln("- - - - - - - - - - - - - - - -");
    }

    // Footer
    laporan.writeln("");
    laporan.writeln("End of Report");
    laporan.writeln("--------------------------------");

    // Eksekusi Share
    Share.share(laporan.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // Tombol Refresh
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: _refreshRiwayat,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),

      body: Column(
        children: [
          // === HEADER RIWAYAT ===
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Riwayat Transaksi",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${_riwayatList.length} Transaksi tercatat",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
                // Tombol Cetak / Share
                ElevatedButton.icon(
                  onPressed: _shareLaporanRiwayat,
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text("Cetak / Share"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    foregroundColor: Colors.blueAccent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // === LIST RIWAYAT ===
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _riwayatList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off,
                          size: 70,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Belum ada riwayat transaksi",
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _riwayatList.length,
                    itemBuilder: (context, index) {
                      final item = _riwayatList[index];
                      final isMasuk = item['tipe'] == 'Masuk';

                      return Card(
                        elevation: 0, 
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isMasuk
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isMasuk
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: isMasuk ? Colors.green : Colors.red,
                              size: 24,
                            ),
                          ),
                          title: Text(
                            item['nama_barang'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.grey[500],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatTanggal(item['tanggal']),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isMasuk ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${isMasuk ? '+' : '-'} ${item['jumlah']}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
