import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/company/models/company.dart';
import '../../features/anchor/models/anchor.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._init();
  static Database? _database;

  LocalDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dam_tracker_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE companies (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE anchors (
        id TEXT PRIMARY KEY,
        companyId TEXT NOT NULL,
        holeNo TEXT NOT NULL,
        rd TEXT NOT NULL,
        depth TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        FOREIGN KEY (companyId) REFERENCES companies (id) ON DELETE CASCADE
      )
    ''');
  }

  // ==========================================
  // COMPANY CRUD OPERATIONS
  // ==========================================
  Future<void> insertCompany(Company company) async {
    final db = await instance.database;
    await db.insert('companies', {'id': company.id, 'name': company.name},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Company>> getAllCompanies() async {
    final db = await instance.database;
    final result = await db.query('companies');
    return result
        .map((json) => Company(
              id: json['id'] as String,
              name: json['name'] as String,
            ))
        .toList();
  }

  // THIS IS THE MISSING COMPANY FUNCTION
  Future<void> deleteCompany(String id) async {
    final db = await instance.database;
    await db.delete('companies', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // ANCHOR CRUD OPERATIONS
  // ==========================================
  Future<void> insertAnchor(Anchor anchor) async {
    final db = await instance.database;
    await db.insert(
        'anchors',
        {
          'id': anchor.id,
          'companyId': anchor.companyId,
          'holeNo': anchor.holeNo,
          'rd': anchor.rd,
          'depth': anchor.depth,
          'date': anchor.date.toIso8601String(),
          'description': anchor.description,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Anchor>> getAnchorsForCompany(String companyId) async {
    final db = await instance.database;
    final result = await db
        .query('anchors', where: 'companyId = ?', whereArgs: [companyId]);
    return result
        .map((json) => Anchor(
              id: json['id'] as String,
              companyId: json['companyId'] as String,
              holeNo: json['holeNo'] as String,
              rd: json['rd'] as String,
              depth: json['depth'] as String,
              date: DateTime.parse(json['date'] as String),
              description: json['description'] as String,
            ))
        .toList();
  }

  // THIS IS THE MISSING ANCHOR FUNCTION
  Future<void> deleteAnchor(String id) async {
    final db = await instance.database;
    await db.delete('anchors', where: 'id = ?', whereArgs: [id]);
  }
}
