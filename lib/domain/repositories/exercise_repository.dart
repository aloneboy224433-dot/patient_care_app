import '../../data/local/daos/exercise_dao.dart';
import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/exercise_model.dart';
import '../../data/models/audit_log_model.dart';
import '../../core/utils/date_utils.dart';

class ExerciseRepository {
  final ExerciseDao _exerciseDao = ExerciseDao();
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<int> saveExercise(ExerciseModel exercise, int userId) async {
    final id = await _exerciseDao.insertExercise(exercise);
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'RECORDED_EXERCISE',
      tableName: 'exercises',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return id;
  }

  Future<List<ExerciseModel>> getExercisesByDate(String date) async {
    return await _exerciseDao.getExercisesByDate(date);
  }

  Future<List<ExerciseModel>> getAllExercises({int limit = 50}) async {
    return await _exerciseDao.getAllExercises(limit: limit);
  }

  Future<int> getExerciseCountByDate(String date) async {
    return await _exerciseDao.getExerciseCountByDate(date);
  }

  Future<int> deleteExercise(int id, int userId) async {
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'DELETED_EXERCISE',
      tableName: 'exercises',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return await _exerciseDao.deleteExercise(id);
  }
}
