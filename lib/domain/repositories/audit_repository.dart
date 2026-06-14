import '../../data/local/daos/audit_log_dao.dart';
import '../../data/models/audit_log_model.dart';

class AuditRepository {
  final AuditLogDao _auditLogDao = AuditLogDao();

  Future<List<AuditLogModel>> getRecentLogs({int limit = 50}) async {
    return await _auditLogDao.getRecentLogs(limit: limit);
  }

  Future<List<AuditLogModel>> getLogsByUser(int userId, {int limit = 50}) async {
    return await _auditLogDao.getLogsByUser(userId, limit: limit);
  }

  Future<List<AuditLogModel>> getLogsByAction(String action, {int limit = 50}) async {
    return await _auditLogDao.getLogsByAction(action, limit: limit);
  }
}
