import '../../data/local/daos/toileting_dao.dart';
import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/toileting_model.dart';
import '../../data/models/audit_log_model.dart';
import '../../core/utils/date_utils.dart';

class ToiletingRepository {
  final ToiletingDao _toiletingDao = ToiletingDao();
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<int> saveToileting(ToiletingModel toileting, int userId) async {
    final id = await _toiletingDao.insertToileting(toileting);
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'RECORDED_TOILETING',
      tableName: 'toileting',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return id;
  }

  Future<List<ToiletingModel>> getToiletingByDate(String date) async {
    return await _toiletingDao.getToiletingByDate(date);
  }

  Future<List<ToiletingModel>> getAllToileting({int limit = 50}) async {
    return await _toiletingDao.getAllToileting(limit: limit);
  }

  Future<int> getToiletingCountByDate(String date) async {
    return await _toiletingDao.getToiletingCountByDate(date);
  }

  Future<int> deleteToileting(int id, int userId) async {
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'DELETED_TOILETING',
      tableName: 'toileting',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));
    return await _toiletingDao.deleteToileting(id);
  }
}
