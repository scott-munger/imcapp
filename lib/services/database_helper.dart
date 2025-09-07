import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'imc_database.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE imc_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        age INTEGER NOT NULL,
        imc REAL NOT NULL,
        category TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  Future<int> createUser(String username, String email, String password) async {
    final db = await database;
    return await db.insert('users', {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>?> getUser(String email, String password) async {
    final db = await database;
    List<Map<String, dynamic>> users = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return users.isNotEmpty ? users.first : null;
  }

  Future<int> insertImcRecord(
    int userId,
    double weight,
    double height,
    int age,
    double imc,
    String category,
  ) async {
    final db = await database;
    return await db.insert('imc_records', {
      'user_id': userId,
      'weight': weight,
      'height': height,
      'age': age,
      'imc': imc,
      'category': category,
    });
  }

  Future<List<Map<String, dynamic>>> getImcRecords(int userId) async {
    final db = await database;
    return await db.query(
      'imc_records',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateImcRecord(
    int id,
    double weight,
    double height,
    int age,
    double imc,
    String category,
  ) async {
    final db = await database;
    return await db.update(
      'imc_records',
      {
        'weight': weight,
        'height': height,
        'age': age,
        'imc': imc,
        'category': category,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteImcRecord(int id) async {
    final db = await database;
    return await db.delete('imc_records', where: 'id = ?', whereArgs: [id]);
  }
}
