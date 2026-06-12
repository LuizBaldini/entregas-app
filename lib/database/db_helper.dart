import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/entrega.dart';
import 'firebase_helper.dart';

class DBHelper {
  static Database? _db;
  static bool _sincronizando = false;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'entregas.db');
    return openDatabase(
      path,
      version: 2,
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
            dataHora TEXT,
            firebaseKey TEXT,
            sincronizado INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE entregas ADD COLUMN firebaseKey TEXT');
          await db.execute(
            'ALTER TABLE entregas ADD COLUMN sincronizado INTEGER DEFAULT 0',
          );
        }
      },
    );
  }

  static Future<bool> _temInternet() async {
    try {
      final result = await Connectivity().checkConnectivity().timeout(
        const Duration(seconds: 3),
      );
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }

  // Sincroniza apenas o que mudou entre SQLite e Firebase
  static Future<void> _sincronizarComFirebase() async {
    if (_sincronizando) return;
    if (!await _temInternet()) return;

    _sincronizando = true;

    try {
      final db = await database;

      // 1. Busca registros não sincronizados (novos ou editados)
      final pendentes = await db.query(
        'entregas',
        where: 'sincronizado = ?',
        whereArgs: [0],
      );

      for (final map in pendentes) {
        final entrega = Entrega.fromMap(map);

        if (entrega.firebaseKey == null) {
          // Novo registro — cria no Firebase
          final novaRef = FirebaseHelper.getRef().push();
          final firebaseKey = novaRef.key;
          await novaRef.set(entrega.toFirebaseMap());

          // Salva a firebaseKey no SQLite
          await db.update(
            'entregas',
            {'firebaseKey': firebaseKey, 'sincronizado': 1},
            where: 'id = ?',
            whereArgs: [entrega.id],
          );
        } else {
          // Registro existente — atualiza no Firebase
          await FirebaseHelper.getRef()
              .child(entrega.firebaseKey!)
              .update(entrega.toFirebaseMap());

          await db.update(
            'entregas',
            {'sincronizado': 1},
            where: 'id = ?',
            whereArgs: [entrega.id],
          );
        }
      }

      // 2. Verifica registros excluídos do SQLite que ainda estão no Firebase
      final todosLocal = await db.query('entregas', columns: ['firebaseKey']);
      final keysLocais = todosLocal
          .map((m) => m['firebaseKey'] as String?)
          .whereType<String>()
          .toSet();

      // Busca todas as keys do Firebase
      final snapshot = await FirebaseHelper.getRef().get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        for (final key in data.keys) {
          if (!keysLocais.contains(key.toString())) {
            // Existe no Firebase mas não no SQLite — excluir do Firebase
            await FirebaseHelper.getRef().child(key.toString()).remove();
          }
        }
      }
    } catch (e) {
      // Firebase falhou, tenta na próxima vez
    } finally {
      _sincronizando = false;
    }
  }

  // Inserir — salva no SQLite IMEDIATAMENTE, sincroniza em segundo plano
  static Future<void> inserir(Entrega entrega) async {
    final db = await database;

    await db.insert('entregas', {
      ...entrega.toMap(),
      'firebaseKey': null,
      'sincronizado': 0, // pendente
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    Future.microtask(() => _sincronizarComFirebase());
  }

  // Listar — sempre do SQLite, sincroniza em segundo plano
  static Future<List<Entrega>> listar() async {
    Future.microtask(() => _sincronizarComFirebase());

    final db = await database;
    final maps = await db.query('entregas', orderBy: 'id DESC');
    return maps.map((m) => Entrega.fromMap(m)).toList();
  }

  // Atualizar — salva no SQLite IMEDIATAMENTE, sincroniza em segundo plano
  static Future<void> atualizar(Entrega entrega) async {
    final db = await database;

    await db.update(
      'entregas',
      {
        ...entrega.toMap(),
        'firebaseKey': entrega.firebaseKey,
        'sincronizado': 0, // marca como pendente para sincronizar
      },
      where: 'id = ?',
      whereArgs: [entrega.id],
    );

    Future.microtask(() => _sincronizarComFirebase());
  }

  // Excluir — remove do SQLite IMEDIATAMENTE, sincroniza em segundo plano
  static Future<void> excluir(int id, {String? firebaseKey}) async {
    final db = await database;

    await db.delete('entregas', where: 'id = ?', whereArgs: [id]);

    // Se tiver internet, exclui direto do Firebase
    Future.microtask(() async {
      if (firebaseKey != null && await _temInternet()) {
        try {
          await FirebaseHelper.excluir(firebaseKey);
        } catch (e) {
          // Firebase falhou, a sincronização vai limpar depois
        }
      }
    });
  }
}
