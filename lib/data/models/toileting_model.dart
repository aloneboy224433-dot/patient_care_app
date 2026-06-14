import 'package:equatable/equatable.dart';

class ToiletingModel extends Equatable {
  final int? id;
  final int recordedBy;
  final String recordDate;
  final String? recordTime;
  final String? type;
  final String? amount;
  final String? color;
  final String? notes;

  const ToiletingModel({
    this.id,
    required this.recordedBy,
    required this.recordDate,
    this.recordTime,
    this.type,
    this.amount,
    this.color,
    this.notes,
  });

  factory ToiletingModel.fromMap(Map<String, dynamic> map) {
    return ToiletingModel(
      id: map['id'] as int?,
      recordedBy: map['recorded_by'] as int,
      recordDate: map['record_date'] as String,
      recordTime: map['record_time'] as String?,
      type: map['type'] as String?,
      amount: map['amount'] as String?,
      color: map['color'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recorded_by': recordedBy,
      'record_date': recordDate,
      'record_time': recordTime,
      'type': type,
      'amount': amount,
      'color': color,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [id, recordedBy, recordDate];
}
