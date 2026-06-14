import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../../models/patient_model.dart';

class PatientDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<PatientModel?> getPatient() async {
    final db = await _dbHelper.database;
    final results = await db.query('patient', limit: 1);

    if (results.isNotEmpty) {
      return PatientModel.fromMap(results.first);
    }
    return null;
  }

  Future<int> updatePatient(PatientModel patient) async {
    final db = await _dbHelper.database;
    return await db.update(
      'patient',
      patient.toMap(),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
  }
}
