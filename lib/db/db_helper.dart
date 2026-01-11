import 'package:sqflite/sqflite.dart'; // Package database sqflite
import 'package:path/path.dart'; // Package path lokasi database
import '../models/barang.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gudangku.db');
    return _database!;
  }
  // Inisialisasi Database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    // versi 4 
    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }
  // Fungsi Create Database
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // Tabel Barang
    await db.execute('''
      CREATE TABLE barang ( 
        id $idType, 
        nama $textType,
        stok $intType,
        harga $intType,
        deskripsi TEXT,
        fitur TEXT,
        createdAt TEXT
      )
    ''');

    // Tabel Riwayat 
    await db.execute('''
      CREATE TABLE riwayat (
        id $idType,
        nama_barang $textType,
        jumlah $intType,
        tipe $textType, 
        tanggal $textType
      )
    ''');
  }

  // Fungsi Upgrade Database
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Versi 3 
    if (oldVersion < 3) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const intType = 'INTEGER NOT NULL';
      // Tabel Riwayat
      await db.execute('''
        CREATE TABLE IF NOT EXISTS riwayat (
          id $idType,
          nama_barang $textType,
          jumlah $intType,
          tipe $textType, 
          tanggal $textType
        )
      ''');
    }

    if (oldVersion < 4) {
      // Upgrade ke versi 4: Tambah kolom fitur di tabel barang
      await db.execute("ALTER TABLE barang ADD COLUMN fitur TEXT DEFAULT ''");
    }
  }

  // Tambah barang
  Future<int> create(Barang barang) async {
    final db = await instance.database;
    return await db.insert('barang', barang.toMap());
  }

  // Ambil barang (home)
  Future<Barang> read(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'barang',
      columns: ['id', 'nama', 'stok', 'harga', 'deskripsi', 'createdAt'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Barang.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  //
  Future<List<Barang>> readAllBarang() async {
    final db = await instance.database;
    final result = await db.query(
      'barang',
      orderBy: 'createdAt DESC',
    ); // urutan dari yang terbaru
    return result.map((json) => Barang.fromMap(json)).toList();
  }

  // Edit barang
  Future<int> update(Barang barang) async {
    final db = await instance.database;
    return db.update(
      'barang',
      barang.toMap(),
      where: 'id = ?',
      whereArgs: [barang.id],
    );
  }

  // Hapus barang
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('barang', where: 'id = ?', whereArgs: [id]);
  }

  // === Riwayat Mutasi Stok ===
  // Catat riwayat
  Future<int> addRiwayat(String namaBarang, int jumlah, String tipe) async {
    final db = await instance.database;
    final data = {
      'nama_barang': namaBarang,
      'jumlah': jumlah,
      'tipe': tipe, // "Masuk" atau "Keluar"
      'tanggal': DateTime.now().toString(), // Tgl & waktu sekarang
    };
    return await db.insert('riwayat', data);
  }

  // Ambil semua riwayat
  Future<List<Map<String, dynamic>>> getAllRiwayat() async {
    final db = await instance.database;
    // urutan dari yang terbaru
    return await db.query('riwayat', orderBy: 'tanggal DESC');
  }

  //
  Future<Barang> readBarang(int id) async {
    final db = await instance.database;

    // 
    final maps = await db.query(
      'barang', //
      columns: [
        'id',
        'nama',
        'stok',
        'harga',
        'deskripsi',
        'fitur',
        'createdAt',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    // 
    if (maps.isNotEmpty) {
      return Barang.fromMap(maps.first); //
    } else {
      throw Exception('ID $id not found');
    }
  }
}
