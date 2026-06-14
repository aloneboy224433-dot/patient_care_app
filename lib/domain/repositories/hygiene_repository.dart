import '../../data/local/daos/hygiene_dao.dart';
import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/hygiene_model.dart';
import '../../data/models/audit_log_model.dart';
import '../../core/utils/date_utils.dart';

class HygieneRepository {
  final HygieneDao _hygieneDao = HygieneDao();
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<int> saveHygiene(HygieneModel hygiene, int userId) async {
    final id = await _hygieneDao.insertHygiene(hygiene);
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'RECORDED_HYGIENE',
      tableName: 'hygiene',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return id;
  }

  Future<List<HygieneModel>> getHygieneByDate(String date) async {
    return await _hygieneDao.getHygieneByDate(date);
  }

  Future<List<HygieneModel>> getAllHygiene({int limit = 50}) async {
    return await _hygieneDao.getAllHygiene(limit: limit);
  }

  Future<int> getHygieneCountByDate(String date) async {
    return await _hygieneDao.getHygieneCountByDate(date);
  }

  Future<int> deleteHygiene(int id, int userId) async {
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'DELETED_HYGIENE',
      tableName: 'hygiene',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return await _hygieneDao.deleteHygiene(id);
  }
}
