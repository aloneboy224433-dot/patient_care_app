import 'package:equatable/equatable.dart';

class HygieneModel extends Equatable {
  final int? id;
  final int recordedBy;
  final String bathDate;
  final String? bathTime;
  final String? bathType;
  final String? skinCondition;
  final String? notes;

  const HygieneModel({
    this.id,
    required this.recordedBy,
    required this.bathDate,
    this.bathTime,
    this.bathType,
    this.skinCondition,
    this.notes,
  });

  factory HygieneModel.fromMap(Map<String, dynamic> map) {
    return HygieneModel(
      id: map['id'] as int?,
      recordedBy: map['recorded_by'] as int,
      bathDate: map['bath_date'] as String,
      bathTime: map['bath_time'] as String?,
      bathType: map['bath_type'] as String?,
      skinCondition: map['skin_condition'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recorded_by': recordedBy,
      'bath_date': bathDate,
      'bath_time': bathTime,
      'bath_type': bathType,
      'skin_condition': skinCondition,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [id, recordedBy, bathDate];
}
