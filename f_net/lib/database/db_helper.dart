import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();

  factory DBHelper() {
    return _instance;
  }

  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      await _ensureDatabaseReady(_database!);
      return _database!;
    }

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'f_net.db');

    final db = await openDatabase(
      path,
      version: 12,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    await _ensureDatabaseReady(db);
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createSessionsTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _ensureDatabaseReady(db);
  }

  Future<void> _ensureDatabaseReady(Database db) async {
    await _createSessionsTable(db);

    await _ensureColumn(
      db: db,
      tableName: 'sessions',
      columnName: 'bookingId',
      alterQuery: 'ALTER TABLE sessions ADD COLUMN bookingId INTEGER',
    );

    await _ensureColumn(
      db: db,
      tableName: 'sessions',
      columnName: 'userId',
      alterQuery: 'ALTER TABLE sessions ADD COLUMN userId INTEGER',
    );

    await _ensureColumn(
      db: db,
      tableName: 'sessions',
      columnName: 'kategori',
      alterQuery: "ALTER TABLE sessions ADD COLUMN kategori TEXT DEFAULT ''",
    );

    await _ensureColumn(
      db: db,
      tableName: 'sessions',
      columnName: 'durasiPaketMenit',
      alterQuery:
          'ALTER TABLE sessions ADD COLUMN durasiPaketMenit INTEGER DEFAULT 0',
    );
  }

  Future<void> _createSessionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingId INTEGER,
        userId INTEGER,
        computerId INTEGER NOT NULL,
        nomorKomputer TEXT NOT NULL,
        kategori TEXT DEFAULT '',
        namaPelanggan TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT,
        durasiPaketMenit INTEGER DEFAULT 0,
        durasiMenit INTEGER DEFAULT 0,
        totalHarga REAL DEFAULT 0,
        status TEXT NOT NULL
      )
    ''');
  }

  Future<void> _ensureColumn({
    required Database db,
    required String tableName,
    required String columnName,
    required String alterQuery,
  }) async {
    final result = await db.rawQuery('PRAGMA table_info($tableName)');

    final columnExists = result.any(
      (column) => column['name'] == columnName,
    );

    if (!columnExists) {
      await db.execute(alterQuery);
    }
  }

  int getIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double getDoubleValue(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getActiveSessions() async {
    final db = await database;

    return db.query(
      'sessions',
      where: 'status = ?',
      whereArgs: ['Aktif'],
      orderBy: 'id DESC',
    );
  }

  Future<int> startBilling({
    int? bookingId,
    required int userId,
    required int computerId,
    required String nomorKomputer,
    required String kategori,
    required String namaMember,
    required int durasiJam,
  }) async {
    final db = await database;

    final activeSession = await db.query(
      'sessions',
      where: 'computerId = ? AND status = ?',
      whereArgs: [computerId, 'Aktif'],
      limit: 1,
    );

    if (activeSession.isNotEmpty) {
      throw Exception('Komputer ini sedang dipakai.');
    }

    final durasiPaketMenit = durasiJam * 60;

    return db.insert('sessions', {
      'bookingId': bookingId,
      'userId': userId,
      'computerId': computerId,
      'nomorKomputer': nomorKomputer,
      'kategori': kategori,
      'namaPelanggan': namaMember,
      'startTime': DateTime.now().toIso8601String(),
      'endTime': null,
      'durasiPaketMenit': durasiPaketMenit,
      'durasiMenit': 0,
      'totalHarga': 0,
      'status': 'Aktif',
    });
  }

  Future<Map<String, dynamic>?> stopBilling({
    required int sessionId,
    required int computerId,
    required double hargaPerJam,
  }) async {
    final db = await database;

    final sessionResult = await db.query(
      'sessions',
      where: 'id = ? AND status = ?',
      whereArgs: [sessionId, 'Aktif'],
      limit: 1,
    );

    if (sessionResult.isEmpty) {
      return null;
    }

    final session = sessionResult.first;

    final startTime = DateTime.parse(session['startTime'].toString());
    final endTime = DateTime.now();

    int durasiMenit = endTime.difference(startTime).inMinutes;

    if (durasiMenit <= 0) {
      durasiMenit = 1;
    }

    final paketMenit = getIntValue(session['durasiPaketMenit']);
    final menitTagihan = durasiMenit > paketMenit ? durasiMenit : paketMenit;
    final totalHarga = (hargaPerJam / 60) * menitTagihan;

    await db.update(
      'sessions',
      {
        'endTime': endTime.toIso8601String(),
        'durasiMenit': durasiMenit,
        'totalHarga': totalHarga,
        'status': 'Selesai',
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );

    return {
      'bookingId': session['bookingId'],
      'durasiMenit': durasiMenit,
      'durasiTagihanMenit': menitTagihan,
      'totalHarga': totalHarga,
    };
  }

  Future<List<Map<String, dynamic>>> getBillingHistory() async {
    final db = await database;

    return db.query(
      'sessions',
      where: 'status = ?',
      whereArgs: ['Selesai'],
      orderBy: 'id DESC',
    );
  }
}