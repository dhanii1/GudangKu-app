
class Barang {
  final int? id;
  final String nama;
  final int stok;
  final int harga;
  final String deskripsi;
  final String fitur;
  final String createdAt;

  // Membuat object Barang
  Barang({
    this.id,
    required this.nama,
    required this.stok,
    required this.harga,
    this.deskripsi = '',
    this.fitur = '',
    required this.createdAt,
  });

  // Mengambil data dari Database
  factory Barang.fromMap(Map<String, dynamic> json) {
    return Barang(
      id: json['id'],
      nama: json['nama'],
      stok: json['stok'],
      harga: json['harga'],
      deskripsi: json['deskripsi'] ?? '',
      fitur: json['fitur'] ?? '',
      createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
    );
  }

  // Mengirim data ke Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'stok': stok,
      'harga': harga,
      'deskripsi': deskripsi,
      'fitur': fitur, 
      'createdAt': createdAt,
    };
  }

  // Mengedit data barang
  Barang copy({
    int? id,
    String? nama,
    int? stok,
    int? harga,
    String? deskripsi,
    String? fitur,
    String? createdAt,
  }) {
    return Barang(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      stok: stok ?? this.stok,
      harga: harga ?? this.harga,
      deskripsi: deskripsi ?? this.deskripsi,
      fitur: fitur ?? this.fitur,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
