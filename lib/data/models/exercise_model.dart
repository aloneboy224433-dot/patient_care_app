import 'package:equatable/equatable.dart';

class ExerciseModel extends Equatable {
  final int? id;
  final int recordedBy;
  final String exerciseDate;
  final String? exerciseType;
  final String? therapistName;
  final String? startTime;
  final int? durationMinutes;
  final String? exercisesDone;
  final String? patientResponse;
  final String? notes;

  const ExerciseModel({
    this.id,
    required this.recordedBy,
    required this.exerciseDate,
    this.exerciseType,
    this.therapistName,
    this.startTime,
    this.durationMinutes,
    this.exercisesDone,
    this.patientResponse,
    this.notes,
  });

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] as int?,
      recordedBy: map['recorded_by'] as int,
      exerciseDate: map['exercise_date'] as String,
      exerciseType: map['exercise_type'] as String?,
      therapistName: map['therapist_name'] as String?,
      startTime: map['start_time'] as String?,
      durationMinutes: map['duration_minutes'] as int?,
      exercisesDone: map['exercises_done'] as String?,
      patientResponse: map['patient_response'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recorded_by': recordedBy,
      'exercise_date': exerciseDate,
      'exercise_type': exerciseType,
      'therapist_name': therapistName,
      'start_time': startTime,
      'duration_minutes': durationMinutes,
      'exercises_done': exercisesDone,
      'patient_response': patientResponse,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [id, recordedBy, exerciseDate];
}
