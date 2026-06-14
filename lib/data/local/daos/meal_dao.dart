import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/meal_model.dart';

class MealDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertMeal(MealModel meal) async {
    final db = await _dbHelper.database;
    return await db.insert('meals', meal.toMap());
  }

  Future<List<MealModel>> getMealsByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'meals',
      where: 'meal_date = ?',
      whereArgs: [date],
      orderBy: 'time_served DESC',
    );
    return results.map((map) => MealModel.fromMap(map)).toList();
  }

  Future<List<MealModel>> getAllMeals({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'meals',
      orderBy: 'meal_date DESC, time_served DESC',
      limit: limit,
    );
    return results.map((map) => MealModel.fromMap(map)).toList();
  }

  Future<int> getMealsCountByDate(String date) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT COUNT(*) as count FROM meals WHERE meal_date = ?
    ''', [date]);
    return (results.first['count'] as num).toInt();
  }

  Future<int> deleteMeal(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'meals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
