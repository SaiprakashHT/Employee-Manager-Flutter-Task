import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/employee.dart';

class LocalDbService {
  static final LocalDbService _instance = LocalDbService._internal();
  factory LocalDbService() => _instance;
  LocalDbService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'employees_cache.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE employees (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT,
            department TEXT NOT NULL,
            position TEXT NOT NULL,
            date_of_joining TEXT NOT NULL,
            is_active INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE cache_meta (
            key TEXT PRIMARY KEY,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> cacheEmployees(List<Employee> employees) async {
    final db = await database;
    final batch = db.batch();

    batch.delete('employees');
    for (final emp in employees) {
      batch.insert('employees', {
        'id': emp.id,
        'name': emp.name,
        'email': emp.email,
        'phone': emp.phone,
        'department': emp.department,
        'position': emp.position,
        'date_of_joining': emp.dateOfJoining.toIso8601String(),
        'is_active': emp.isActive ? 1 : 0,
      });
    }
    batch.delete('cache_meta', where: 'key = ?', whereArgs: ['employees']);
    batch.insert('cache_meta', {
      'key': 'employees',
      'updated_at': DateTime.now().toIso8601String(),
    });

    await batch.commit(noResult: true);
  }

  Future<List<Employee>> getCachedEmployees() async {
    final db = await database;
    final rows = await db.query('employees');

    if (rows.isEmpty) return [];

    return rows.map((row) {
      return Employee(
        id: row['id'] as int,
        name: row['name'] as String,
        email: row['email'] as String,
        phone: row['phone'] as String?,
        department: row['department'] as String,
        position: row['position'] as String,
        dateOfJoining: DateTime.parse(row['date_of_joining'] as String),
        isActive: (row['is_active'] as int) == 1,
      );
    }).toList();
  }

  Future<DateTime?> getLastUpdated() async {
    final db = await database;
    final rows = await db.query(
      'cache_meta',
      where: 'key = ?',
      whereArgs: ['employees'],
    );
    if (rows.isEmpty) return null;
    return DateTime.parse(rows.first['updated_at'] as String);
  }

  Future<bool> hasCachedData() async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM employees'));
    return (count ?? 0) > 0;
  }
}
