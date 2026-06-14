import 'package:equatable/equatable.dart';

class PatientModel extends Equatable {
  final int id;
  final String fullName;
  final String dateOfBirth;
  final String diagnosis;
  final String roomNumber;
  final String admissionDate;

  const PatientModel({
    required this.id,
    required this.fullName,
    required this.dateOfBirth,
    required this.diagnosis,
    required this.roomNumber,
    required this.admissionDate,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      id: map['id'] as int,
      fullName: map['full_name'] as String,
      dateOfBirth: map['date_of_birth'] as String,
      diagnosis: map['diagnosis'] as String,
      roomNumber: map['room_number'] as String,
      admissionDate: map['admission_date'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'date_of_birth': dateOfBirth,
      'diagnosis': diagnosis,
      'room_number': roomNumber,
      'admission_date': admissionDate,
    };
  }

  @override
  List<Object?> get props => [id, fullName, roomNumber, diagnosis];
}
