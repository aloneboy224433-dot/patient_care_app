import 'package:equatable/equatable.dart';

class AuditLogModel extends Equatable {
  final int? id;
  final int userId;
  final String action;
  final String? tableName;
  final int? recordId;
  final String timestamp;

  const AuditLogModel({
    this.id,
    required this.userId,
    required this.action,
    this.tableName,
    this.recordId,
    required this.timestamp,
  });

  factory AuditLogModel.fromMap(Map<String, dynamic> map) {
    return AuditLogModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      action: map['action'] as String,
      tableName: map['table_name'] as String?,
      recordId: map['record_id'] as int?,
      timestamp: map['timestamp'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'action': action,
      'table_name': tableName,
      'record_id': recordId,
      'timestamp': timestamp,
    };
  }

  @override
  List<Object?> get props => [id, userId, action, timestamp];
}
