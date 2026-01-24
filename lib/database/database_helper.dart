import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uniba/models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('uniba.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        nim $textType UNIQUE,
        password $textType,
        nama $textType,
        email $textType,
        telepon $textNullable,
        prodi $textNullable,
        semester $textNullable,
        alamat $textNullable,
        foto_profil $textNullable,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Insert user default untuk testing
    await db.insert('users', {
      'nim': '14012300005',
      'password': 'password123',
      'nama': 'Muhammad Febri Adi Nugroho',
      'email': 'febri@uniba.ac.id',
      'telepon': '+62 812 3456 7890',
      'prodi': 'Teknik Informatika',
      'semester': 'Semester 5',
      'alamat': 'Jl. Raya Serang No. 123, Banten',
      'foto_profil': null,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // CRUD Operations
  Future<User> createUser(User user) async {
    final db = await database;
    final id = await db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  Future<User?> getUserByNim(String nim) async {
    final db = await database;
    final maps = await db.query('users', where: 'nim = ?', whereArgs: [nim]);

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return db.update(
      'users',
      user.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
