import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entrega.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'entregas.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE entregas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            codigo TEXT,
            destinatario TEXT,
            endereco TEXT,
            status TEXT,
            latitude REAL,
            longitude REAL,
            dataHora TEXT
          )
        ''');
      },
    );
  }

  // Inserir
  static Future<void> inserir(Entrega entrega) async {
    final db = await database;
    await db.insert(
      'entregas',
      entrega.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Listar todos
  static Future<List<Entrega>> listar() async {
    final db = await database;
    final maps = await db.query('entregas', orderBy: 'id DESC');
    return maps.map((m) => Entrega.fromMap(m)).toList();
  }

  // Atualizar
  static Future<void> atualizar(Entrega entrega) async {
    final db = await database;
    await db.update(
      'entregas',
      entrega.toMap(),
      where: 'id = ?',
      whereArgs: [entrega.id],
    );
  }

  // Excluir
  static Future<void> excluir(int id) async {
    final db = await database;
    await db.delete('entregas', where: 'id = ?', whereArgs: [id]);
  }
}
