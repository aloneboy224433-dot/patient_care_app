import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT CHECK(role IN ('nurse', 'supervisor')) NOT NULL,
        is_active INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE patient (
        id INTEGER PRIMARY KEY DEFAULT 1,
        full_name TEXT NOT NULL,
        date_of_birth TEXT,
        diagnosis TEXT,
        room_number TEXT,
        admission_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE vitals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_by INTEGER NOT NULL,
        shift TEXT CHECK(shift IN ('day', 'night')) NOT NULL,
        record_time TEXT NOT NULL,
        blood_pressure_sys INTEGER,
        blood_pressure_dia INTEGER,
        pulse INTEGER,
        respiration INTEGER,
        temperature REAL,
        spo2 INTEGER,
        insulin_dose REAL,
        insulin_site TEXT,
        notes TEXT,
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE meals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_by INTEGER NOT NULL,
        meal_date TEXT NOT NULL,
        meal_type TEXT CHECK(meal_type IN ('breakfast', 'lunch', 'dinner')),
        time_served TEXT,
        food_description TEXT,
        amount_eaten TEXT,
        photo_path TEXT,
        medication_given INTEGER DEFAULT 0,
        medication_name TEXT,
        medication_time TEXT,
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE hygiene (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_by INTEGER NOT NULL,
        bath_date TEXT NOT NULL,
        bath_time TEXT,
        bath_type TEXT,
        skin_condition TEXT,
        notes TEXT,
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE toileting (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_by INTEGER NOT NULL,
        record_date TEXT NOT NULL,
        record_time TEXT,
        type TEXT,
        amount TEXT,
        color TEXT,
        notes TEXT,
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recorded_by INTEGER NOT NULL,
        exercise_date TEXT NOT NULL,
        exercise_type TEXT,
        therapist_name TEXT,
        start_time TEXT,
        duration_minutes INTEGER,
        exercises_done TEXT,
        patient_response TEXT,
        notes TEXT,
        FOREIGN KEY (recorded_by) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        action TEXT NOT NULL,
        table_name TEXT,
        record_id INTEGER,
        timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await _insertDefaultData(db);
  }

  Future<void> _insertDefaultData(Database db) async {
    await db.insert('users', {
      'username': 'super1',
      'password_hash': 'super1pass',
      'full_name': 'Supervisor One',
      'role': 'supervisor',
    });
    await db.insert('users', {
      'username': 'super2',
      'password_hash': 'super2pass',
      'full_name': 'Supervisor Two',
      'role': 'supervisor',
    });

    await db.insert('users', {
      'username': 'nurse1',
      'password_hash': 'nurse1pass',
      'full_name': 'Nurse Amina',
      'role': 'nurse',
    });
    await db.insert('users', {
      'username': 'nurse2',
      'password_hash': 'nurse2pass',
      'full_name': 'Nurse Fatima',
      'role': 'nurse',
    });
    await db.insert('users', {
      'username': 'nurse3',
      'password_hash': 'nurse3pass',
      'full_name': 'Nurse Sara',
      'role': 'nurse',
    });

    await db.insert('patient', {
      'full_name': 'Patient Name',
      'date_of_birth': '1950-01-01',
      'diagnosis': 'Diabetes Type 2',
      'room_number': '101',
      'admission_date': '2026-01-01',
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
