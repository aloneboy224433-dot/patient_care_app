import '../../data/local/daos/vitals_dao.dart';
import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/vitals_model.dart';
import '../../data/models/audit_log_model.dart';
import '../../core/utils/date_utils.dart';

class VitalsRepository {
  final VitalsDao _vitalsDao = VitalsDao();
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<int> saveVitals(VitalsModel vitals, int userId) async {
    final id = await _vitalsDao.insertVitals(vitals);

    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'RECORDED_VITALS',
      tableName: 'vitals',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));

    return id;
  }

  Future<List<VitalsModel>> getVitalsByDate(String date) async {
    return await _vitalsDao.getVitalsByDate(date);
  }

  Future<List<VitalsModel>> getVitalsByShift(String date, String shift) async {
    return await _vitalsDao.getVitalsByShift(date, shift);
  }

  Future<List<VitalsModel>> getAllVitals({int limit = 50}) async {
    return await _vitalsDao.getAllVitals(limit: limit);
  }

  Future<Map<String, int>> getVitalsCountByShift(String date) async {
    return await _vitalsDao.getVitalsCountByShift(date);
  }

  Future<int> deleteVitals(int id, int userId) async {
    await _auditLogDao.insertAuditLog(AuditLogModel(
      userId: userId,
      action: 'DELETED_VITALS',
      tableName: 'vitals',
      recordId: id,
      timestamp: AppDateUtils.formatDateTime(DateTime.now()),
    ));

    return await _vitalsDao.deleteVitals(id);
  }
}
