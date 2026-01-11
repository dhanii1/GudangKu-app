# gudangku

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# ========== GudangKu - Inventory Management App ==========
**GudangKu** adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu pemilik usaha kecil menengah (UMKM) dalam mengelola stok barang, memantau aset, dan mencatat riwayat keluar-masuk barang secara digital dan offline.

Aplikasi ini dibuat sebagai solusi praktis pengganti pencatatan stok manual, dengan fitur penyimpanan database lokal (SQLite).

## ========== Fitur Utama ==========
* **Dashboard Ringkasan**: Menampilkan total nilai aset toko (Rupiah) dan peringatan barang yang stoknya menipis.
* **Manajemen Barang (CRUD)**:
    * Tambah barang baru dengan detail lengkap (Nama, Harga, Stok, Deskripsi).
    * **Fitur/Spesifikasi Dinamis**: Bisa menambahkan poin spesifikasi barang sebanyak yang diinginkan.
    * Edit dan Hapus data barang.
* **Format Mata Uang**: Input dan tampilan harga otomatis menggunakan format Rupiah (Rp).
* **Riwayat Stok**: Mencatat aktivitas barang masuk dan keluar (History).
* **Profil & Pengaturan Toko**: Mengubah nama dan alamat toko (disimpan menggunakan Shared Preferences).
* **Fitur Berbagi (Share)**:
    * Bagikan detail barang ke aplikasi lain (WhatsApp, dll).
    * Bagikan laporan stok opname ke owner.
* **Login Sederhana**: Sistem autentikasi admin sederhana untuk keamanan akses.

## ========== Teknologi yang Digunakan ==========
* **Framework**: [Flutter](https://flutter.dev/) (Dart)
* **Database**: [sqflite](https://pub.dev/packages/sqflite) (SQLite Local DB)
* **State Management**: `setState` (Native)
* **Penyimpanan Ringan**: [shared_preferences](https://pub.dev/packages/shared_preferences) (Untuk data profil toko)
* **Sharing**: [share_plus](https://pub.dev/packages/share_plus) (Untuk fitur berbagi teks)

## ========== Struktur Project ==========
lib/
|--- db/
|     L--- db_healper.dart              # Konfigurasi database SQLite & Query
|--- models
|     L--- barang.dart                  # Model data (Class Barang)
|--- screens/
|     |--- splash_screen.dart           # Layar pembuka
|     |--- login_screen.dart            # Halaman Login
|     |--- home_screen.dart             # Dashboard utama & Navigasi bawah
|     |--- history_screen.dart          # Halaman riwayat stok
|     |--- profile_screen.dart          # Halaman profil & setting toko
|     |--- detail_barang_screen.dart    # Detail view barang
|     L--- form_barangn.dart            # Form tambah/edit barang
|--- main.dart                          # Entry point aplikasi
