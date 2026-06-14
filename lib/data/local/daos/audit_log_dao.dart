import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/audit_log_model.dart';

class AuditLogDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insertAuditLog(AuditLogModel log) async {
    final db = await _dbHelper.database;
    return await db.insert('audit_log', log.toMap());
  }

  Future<List<AuditLogModel>> getRecentLogs({int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT a.*, u.full_name 
      FROM audit_log a
      JOIN users u ON a.user_id = u.id
      ORDER BY a.timestamp DESC
      LIMIT ?
    ''', [limit]);
    return results.map((map) => AuditLogModel.fromMap(map)).toList();
  }

  Future<List<AuditLogModel>> getLogsByUser(int userId, {int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'audit_log',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return results.map((map) => AuditLogModel.fromMap(map)).toList();
  }

  Future<List<AuditLogModel>> getLogsByAction(String action, {int limit = 50}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'audit_log',
      where: 'action = ?',
      whereArgs: [action],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return results.map((map) => AuditLogModel.fromMap(map)).toList();
  }
}
