import '../../data/local/daos/meal_dao.dart';
import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/meal_model.dart';
import '../../data/models/audit_log_model.dart';
import '../../core/utils/date_utils.dart';

class MealRepository {
  final MealDao _mealDao = MealDao();
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<int> saveMeal(MealModel meal, int userId) async {
    final id = await _mealDao.insertMeal(meal);

    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'RECORDED_MEAL',
      tableName: 'meals',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));

    return id;
  }

  Future<List<MealModel>> getMealsByDate(String date) async {
    return await _mealDao.getMealsByDate(date);
  }

  Future<List<MealModel>> getAllMeals({int limit = 50}) async {
    return await _mealDao.getAllMeals(limit: limit);
  }

  Future<int> getMealsCountByDate(String date) async {
    return await _mealDao.getMealsCountByDate(date);
  }

  Future<int> deleteMeal(int id, int userId) async {
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'DELETED_MEAL',
      tableName: 'meals',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));

    return await _mealDao.deleteMeal(id);
  }
}
