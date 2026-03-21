import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('meliponario.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE productores(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        finca TEXT NOT NULL,
        vereda TEXT NOT NULL,
        contacto TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE especies(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        nombre_cientifico TEXT NOT NULL,
        tipo TEXT NOT NULL,
        observacion TEXT,
        foto1 TEXT,
        foto2 TEXT,
        creada_en TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE produccion(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        especie_id INTEGER NOT NULL,
        produccion_kg REAL NOT NULL,
        colmenas INTEGER NOT NULL,
        observacion TEXT,
        creada_en TEXT NOT NULL,
        FOREIGN KEY (especie_id) REFERENCES especies(id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS especies');
      await db.execute('DROP TABLE IF EXISTS produccion');

      await db.execute('''
        CREATE TABLE especies(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT NOT NULL,
          nombre_cientifico TEXT NOT NULL,
          tipo TEXT NOT NULL,
          observacion TEXT,
          foto1 TEXT,
          foto2 TEXT,
          creada_en TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE produccion(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          especie_id INTEGER NOT NULL,
          produccion_kg REAL NOT NULL,
          colmenas INTEGER NOT NULL,
          observacion TEXT,
          creada_en TEXT NOT NULL,
          FOREIGN KEY (especie_id) REFERENCES especies(id)
        )
      ''');
    }
  }

  Future<Map<String, dynamic>?> getProductorUnico() async {
    final db = await database;
    final result = await db.query(
      'productores',
      orderBy: 'id ASC',
      limit: 1,
    );

    if (result.isEmpty) return null;
    return result.first;
  }

  Future<int> insertProductor(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert('productores', data);
  }

  Future<int> updateProductor(int id, Map<String, dynamic> data) async {
    final db = await database;
    return db.update(
      'productores',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getEspecies() async {
    final db = await database;
    return db.query('especies', orderBy: 'creada_en DESC');
  }

  Future<Map<String, dynamic>?> getEspeciePorId(int id) async {
    final db = await database;
    final result = await db.query(
      'especies',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return result.first;
  }

  Future<int> insertEspecie(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert('especies', data);
  }

  Future<int> updateEspecie(int id, Map<String, dynamic> data) async {
    final db = await database;
    return db.update(
      'especies',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countProduccionPorEspecie(int especieId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM produccion WHERE especie_id = ?',
      [especieId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteEspecie(int id) async {
    final db = await database;
    return db.delete(
      'especies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getProduccionPorEspecie(int especieId) async {
    final db = await database;
    return db.query(
      'produccion',
      where: 'especie_id = ?',
      whereArgs: [especieId],
      orderBy: 'creada_en DESC',
    );
  }

  Future<int> insertProduccion(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert('produccion', data);
  }

  Future<int> updateProduccion(int id, Map<String, dynamic> data) async {
    final db = await database;
    return db.update(
      'produccion',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduccion(int id) async {
    final db = await database;
    return db.delete(
      'produccion',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
