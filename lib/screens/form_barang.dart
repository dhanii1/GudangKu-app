import 'package:flutter/services.dart'; // Package formatter
import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/barang.dart';

class FormBarangScreen extends StatefulWidget {
  final Barang? barang; // Barang yang akan diedit (null jika tambah baru)

  const FormBarangScreen({super.key, this.barang});

  @override
  State<FormBarangScreen> createState() => _FormBarangScreenState();
}

class _FormBarangScreenState extends State<FormBarangScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controller Utama
  late TextEditingController _namaController;
  late TextEditingController _stokController;
  late TextEditingController _hargaController;

  // Controller Deskripsi
  late TextEditingController _deskripsiController;

  // List Fitur/Spesifikasi
  final List<TextEditingController> _listFiturControllers = [];

  bool _isUpdate = false;

  @override
  void initState() {
    super.initState();
    _isUpdate = widget.barang != null;

    _namaController = TextEditingController(text: widget.barang?.nama ?? '');
    _stokController = TextEditingController(
      text: widget.barang?.stok.toString() ?? '',
    );

    // Format Titik
    String initialHarga = widget.barang?.harga.toString() ?? '';
    if (_isUpdate && initialHarga.isNotEmpty) {
      initialHarga = initialHarga.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
    }
    _hargaController = TextEditingController(text: initialHarga);

    // Load Deskripsi jika update
    _deskripsiController = TextEditingController(
      text: widget.barang?.deskripsi ?? '',
    );

    // Load Fitur/Spesifikasi jika update
    if (_isUpdate && widget.barang!.fitur.isNotEmpty) {
      List<String> items = widget.barang!.fitur.split('||');
      for (var item in items) {
        if (item.trim().isNotEmpty) {
          _listFiturControllers.add(TextEditingController(text: item));
        }
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _stokController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    // Bersihkan semua controller di dalam list
    for (var controller in _listFiturControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Fungsi Tambah & Hapus Item di List Fitur
  void _addListItem() {
    setState(() {
      _listFiturControllers.add(TextEditingController());
    });
  }

  void _removeListItem(int index) {
    setState(() {
      _listFiturControllers[index].dispose(); // Hapus dari memori
      _listFiturControllers.removeAt(index); // Hapus dari list
    });
  }

  // Simpan Data Barang ke Database
  Future<void> _saveBarang() async {
    if (_formKey.currentState!.validate()) {
      final nama = _namaController.text;
      final stok = int.parse(_stokController.text);

      // Penghapusan titik sebelum parsing ke int
      final harga = int.parse(_hargaController.text.replaceAll('.', ''));

      final deskripsi = _deskripsiController.text;

      // Gabungkan list fitur menjadi satu string dengan pemisah '||'
      String fiturGabungan = _listFiturControllers
          .map((c) => c.text)
          .where((text) => text.trim().isNotEmpty)
          .join('||');

      if (_isUpdate) {
        // Perbarui Data Lama
        final barangUpdated = widget.barang!.copy(
          nama: nama,
          stok: stok,
          harga: harga,
          deskripsi: deskripsi,
          fitur: fiturGabungan,
        );
        await DatabaseHelper.instance.update(barangUpdated);
      } else {
        // Buat Data Baru
        final barangBaru = Barang(
          nama: nama,
          stok: stok,
          harga: harga,
          deskripsi: deskripsi,
          fitur: fiturGabungan,
          createdAt: DateTime.now().toIso8601String(),
        );
        await DatabaseHelper.instance.create(barangBaru);
      }

      if (mounted) Navigator.pop(context, true);
    }
  }

  // Hlper TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType type = TextInputType.text,
    String? prefix,
    int maxLines = 1,
    bool isNumber = false,
    // Custom Formatter
    List<TextInputFormatter>? customFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        // Format Angka Jika Diperlukan
        inputFormatters:
            customFormatters ??
            (isNumber ? [FilteringTextInputFormatter.digitsOnly] : []),
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          alignLabelWithHint: maxLines > 1,
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.blueAccent)
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label tidak boleh kosong';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(_isUpdate ? "Edit Barang" : "Tambah Barang"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Informasi Dasar Barang
                Text(
                  "Informasi Dasar",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  controller: _namaController,
                  label: "Nama Barang",
                  icon: Icons.inventory_2_outlined,
                ),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _hargaController,
                        label: "Harga",
                        icon: Icons.monetization_on_outlined,
                        type: TextInputType.number,
                        prefix: "Rp ",
                        // Formatter Titik
                        customFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          CurrencyInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildTextField(
                        controller: _stokController,
                        label: "Stok",
                        icon: Icons.tag,
                        type: TextInputType.number,
                        isNumber: true,
                      ),
                    ),
                  ],
                ),

                const Divider(thickness: 2, height: 30),

                // Deskripsi & Fitur Barang
                Text(
                  "Detail Barang",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  controller: _deskripsiController,
                  label: "Deskripsi Lengkap",
                  maxLines: 4,
                  type: TextInputType.multiline,
                ),

                // List Fitur / Spesifikasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Fitur / Spesifikasi (List):",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addListItem,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text("Tambah Item"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blueAccent,
                      ),
                    ),
                  ],
                ),

                if (_listFiturControllers.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: const Text(
                      "Belum ada spesifikasi. Klik 'Tambah Item' untuk menambahkan poin.",
                      style: TextStyle(
                        color: Colors.blueGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),

                ..._listFiturControllers.asMap().entries.map((entry) {
                  int index = entry.key;
                  TextEditingController controller = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 8, color: Colors.grey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: controller,
                            decoration: InputDecoration(
                              hintText: 'Poin ke-${index + 1}',
                              isDense: true,
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Colors.black12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => _removeListItem(index),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 30),

                // save button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: _saveBarang,
                    child: Text(
                      _isUpdate ? "PERBARUI DATA" : "SIMPAN BARANG",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Formatter
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Jika input kosong, kembalikan kosong
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Hilangkan semua titik dari input lama
    String newText = newValue.text.replaceAll('.', '');

    // Memastikan hanya angka yang diinput
    if (!RegExp(r'^[0-9]+$').hasMatch(newText)) {
      return oldValue;
    }

    // Format titik setiap 3 digit
    String formatted = _formatNumber(newText);

    // Kembalikan nilai yang sudah diformat
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatNumber(String s) {
    // Menambahkan titik setiap 3 digit dari belakang
    return s.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
