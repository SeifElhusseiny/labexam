import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqliteAppointmentStore implements AppointmentStore {
  SqliteAppointmentStore({this.databasePath});

  /// Optional full path (or ':memory:'); defaults to a file in the databases dir.
  final String? databasePath;

  static const _table = 'appointments';

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path =
        databasePath ?? p.join(await getDatabasesPath(), 'medibook.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE $_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          doctorId INTEGER NOT NULL,
          doctorName TEXT NOT NULL,
          patientName TEXT NOT NULL,
          phone TEXT NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL,
          userEmail TEXT NOT NULL
        )
      '''),
    );
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _database;
    final map = appointment.toMap()..remove('id');
    return db.insert(_table, map);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _database;
    final dir = VariantConfig.newestBookingsFirst ? 'DESC' : 'ASC';
    final rows = await db.query(
      _table,
      orderBy: 'date $dir, time $dir, id $dir',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
