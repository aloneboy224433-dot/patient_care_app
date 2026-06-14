import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/toileting_model.dart';

class ToiletingDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertToileting(ToiletingModel toileting) async {
    final db = await _dbHelper.database;
    return await db.insert('toileting', toileting.toMap());
  }

  Future<List<ToiletingModel>> getToiletingByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'toileting',
      where: 'record_date = ?',
      whereArgs: [date],
      orderBy: 'record_time DESC',
    );
    return results.map((map) => ToiletingModel.fromMap(map)).toList();
  }

  Future<List<ToiletingModel>> getAllToileting({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'toileting',
      orderBy: 'record_date DESC, record_time DESC',
      limit: limit,
    );
    return results.map((map) => ToiletingModel.fromMap(map)).toList();
  }

  Future<int> getToiletingCountByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT COUNT(*) as count FROM toileting WHERE record_date = ?
    ''', [date]);
    return (results.first['count'] as num).toInt();
  }

  Future<int> deleteToileting(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'toileting',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
