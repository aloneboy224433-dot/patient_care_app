import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/user_model.dart';

class UserDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<UserModel?> getUserByCredentials(
      String username, String password, String role) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'users',
      where: 'username = ? AND password_hash = ? AND role = ? AND is_active = 1',
      whereArgs: [username, password, role],
    );

    if (results.isNotEmpty) {
      return UserModel.fromMap(results.first);
    }
    return null;
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return UserModel.fromMap(results.first);
    }
    return null;
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await _dbHelper.database;
    final results = await db.query('users', orderBy: 'full_name');
    return results.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<List<UserModel>> getUsersByRole(String role) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: [role],
      orderBy: 'full_name',
    );
    return results.map((map) => UserModel.fromMap(map)).toList();
  }
}
