import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/exercise_model.dart';

class ExerciseDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertExercise(ExerciseModel exercise) async {
    final db = await _dbHelper.database;
    return await db.insert('exercises', exercise.toMap());
  }

  Future<List<ExerciseModel>> getExercisesByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'exercises',
      where: 'exercise_date = ?',
      whereArgs: [date],
      orderBy: 'start_time DESC',
    );
    return results.map((map) => ExerciseModel.fromMap(map)).toList();
  }

  Future<List<ExerciseModel>> getAllExercises({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'exercises',
      orderBy: 'exercise_date DESC, start_time DESC',
      limit: limit,
    );
    return results.map((map) => ExerciseModel.fromMap(map)).toList();
  }

  Future<int> getExerciseCountByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT COUNT(*) as count FROM exercises WHERE exercise_date = ?
    ''', [date]);
    return (results.first['count'] as num).toInt();
  }

  Future<int> deleteExercise(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
