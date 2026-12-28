
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  factory DatabaseHelper() {
    return instance;
  }

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('mediconnect.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientName TEXT NOT NULL,
        doctorName TEXT NOT NULL,
        specialty TEXT NOT NULL,
        fee REAL NOT NULL,
        reason TEXT NOT NULL,
        appointmentDate TEXT NOT NULL,
        appointmentTime TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientName TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        appointmentId INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE notifications (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          patientName TEXT NOT NULL,
          title TEXT NOT NULL,
          message TEXT NOT NULL,
          appointmentId INTEGER NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
    }
  }

  Future<int> registerPatient(
      Map<String, dynamic> patient,
      ) async {
    final db = await database;

    return await db.insert(
      'patients',
      patient,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> loginPatient(
      String email,
      String password,
      ) async {
    final db = await database;

    final result = await db.query(
      'patients',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  Future<Map<String, dynamic>?> getPatientByEmail(
      String email,
      ) async {
    final db = await database;

    final result = await db.query(
      'patients',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  Future<int> updatePatient(
      int id,
      Map<String, dynamic> patient,
      ) async {
    final db = await database;

    return await db.update(
      'patients',
      patient,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> addAppointment(
      Map<String, dynamic> appointment,
      ) async {
    final db = await database;

    return await db.transaction((txn) async {
      final appointmentId = await txn.insert(
        'appointments',
        appointment,
      );

      await txn.insert('notifications', {
        'patientName': appointment['patientName'],
        'title': 'Appointment Booked',
        'message':
        'Your appointment with ${appointment['doctorName']} has been booked.',
        'appointmentId': appointmentId,
        'createdAt': DateTime.now().toIso8601String(),
      });

      return appointmentId;
    });
  }

  Future<List<Map<String, dynamic>>> getAppointments(
      String patientName,
      ) async {
    final db = await database;

    return await db.query(
      'appointments',
      where: 'patientName = ?',
      whereArgs: [patientName],
      orderBy: 'id DESC',
    );
  }

  Future<int> updateAppointment(
      int id,
      Map<String, dynamic> appointment,
      ) async {
    final db = await database;

    return await db.update(
      'appointments',
      appointment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> cancelAppointment(int id) async {
    final db = await database;

    return await db.update(
      'appointments',
      {'status': 'Cancelled'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getNotifications(
      String patientName,
      ) async {
    final db = await database;

    return await db.query(
      'notifications',
      where: 'patientName = ?',
      whereArgs: [patientName],
      orderBy: 'id DESC',
    );
  }
}
