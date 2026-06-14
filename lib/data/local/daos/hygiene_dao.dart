import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/hygiene_model.dart';

class HygieneDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertHygiene(HygieneModel hygiene) async {
    final db = await _dbHelper.database;
    return await db.insert('hygiene', hygiene.toMap());
  }

  Future<List<HygieneModel>> getHygieneByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'hygiene',
      where: 'bath_date = ?',
      whereArgs: [date],
      orderBy: 'bath_time DESC',
    );
    return results.map((map) => HygieneModel.fromMap(map)).toList();
  }

  Future<List<HygieneModel>> getAllHygiene({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'hygiene',
      orderBy: 'bath_date DESC, bath_time DESC',
      limit: limit,
    );
    return results.map((map) => HygieneModel.fromMap(map)).toList();
  }

  Future<int> getHygieneCountByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT COUNT(*) as count FROM hygiene WHERE bath_date = ?
    ''', [date]);
    return (results.first['count'] as num).toInt();
  }

  Future<int> deleteHygiene(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'hygiene',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
