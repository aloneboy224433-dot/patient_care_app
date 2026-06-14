import 'package:equatable/equatable.dart';

class VitalsModel extends Equatable {
  final int? id;
  final int recordedBy;
  final String shift;
  final String recordTime;
  final int? bloodPressureSys;
  final int? bloodPressureDia;
  final int? pulse;
  final int? respiration;
  final double? temperature;
  final int? spo2;
  final double? insulinDose;
  final String? insulinSite;
  final String? notes;

  const VitalsModel({
    this.id,
    required this.recordedBy,
    required this.shift,
    required this.recordTime,
    this.bloodPressureSys,
    this.bloodPressureDia,
    this.pulse,
    this.respiration,
    this.temperature,
    this.spo2,
    this.insulinDose,
    this.insulinSite,
    this.notes,
  });

  factory VitalsModel.fromMap(Map<String, dynamic> map) {
    return VitalsModel(
      id: map['id'] as int?,
      recordedBy: map['recorded_by'] as int,
      shift: map['shift'] as String,
      recordTime: map['record_time'] as String,
      bloodPressureSys: map['blood_pressure_sys'] as int?,
      bloodPressureDia: map['blood_pressure_dia'] as int?,
      pulse: map['pulse'] as int?,
      respiration: map['respiration'] as int?,
      temperature: map['temperature'] as double?,
      spo2: map['spo2'] as int?,
      insulinDose: map['insulin_dose'] as double?,
      insulinSite: map['insulin_site'] as String?,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recorded_by': recordedBy,
      'shift': shift,
      'record_time': recordTime,
      'blood_pressure_sys': bloodPressureSys,
      'blood_pressure_dia': bloodPressureDia,
      'pulse': pulse,
      'respiration': respiration,
      'temperature': temperature,
      'spo2': spo2,
      'insulin_dose': insulinDose,
      'insulin_site': insulinSite,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [id, recordedBy, recordTime, shift];
}
