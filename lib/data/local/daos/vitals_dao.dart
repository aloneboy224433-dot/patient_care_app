import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/vitals_model.dart';

class VitalsDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertVitals(VitalsModel vitals) async {
    final db = await _dbHelper.database;
    return await db.insert('vitals', vitals.toMap());
  }

  Future<List<VitalsModel>> getVitalsByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'vitals',
      where: 'date(record_time) = ?',
      whereArgs: [date],
      orderBy: 'record_time DESC',
    );
    return results.map((map) => VitalsModel.fromMap(map)).toList();
  }

  Future<List<VitalsModel>> getVitalsByShift(String date, String shift) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT * FROM vitals 
      WHERE date(record_time) = ? AND shift = ?
      ORDER BY record_time DESC
    ''', [date, shift]);
    return results.map((map) => VitalsModel.fromMap(map)).toList();
  }

  Future<List<VitalsModel>> getAllVitals({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'vitals',
      orderBy: 'record_time DESC',
      limit: limit,
    );
    return results.map((map) => VitalsModel.fromMap(map)).toList();
  }

  Future<Map<String, int>> getVitalsCountByShift(String date) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT shift, COUNT(*) as count 
      FROM vitals 
      WHERE date(record_time) = ? 
      GROUP BY shift
    ''', [date]);

    final Map<String, int> counts = {'day': 0, 'night': 0};
    for (var row in results) {
      final shift = row['shift'] as String;
      final count = (row['count'] as num).toInt();
      counts[shift] = count;
    }
    return counts;
  }

  Future<int> deleteVitals(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'vitals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
