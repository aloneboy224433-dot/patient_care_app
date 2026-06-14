import 'package:equatable/equatable.dart';

class MealModel extends Equatable {
  final int? id;
  final int recordedBy;
  final String mealDate;
  final String mealType;
  final String? timeServed;
  final String? foodDescription;
  final String? amountEaten;
  final String? photoPath;
  final bool medicationGiven;
  final String? medicationName;
  final String? medicationTime;

  const MealModel({
    this.id,
    required this.recordedBy,
    required this.mealDate,
    required this.mealType,
    this.timeServed,
    this.foodDescription,
    this.amountEaten,
    this.photoPath,
    this.medicationGiven = false,
    this.medicationName,
    this.medicationTime,
  });

  factory MealModel.fromMap(Map<String, dynamic> map) {
    return MealModel(
      id: map['id'] as int?,
      recordedBy: map['recorded_by'] as int,
      mealDate: map['meal_date'] as String,
      mealType: map['meal_type'] as String,
      timeServed: map['time_served'] as String?,
      foodDescription: map['food_description'] as String?,
      amountEaten: map['amount_eaten'] as String?,
      photoPath: map['photo_path'] as String?,
      medicationGiven: (map['medication_given'] as int) == 1,
      medicationName: map['medication_name'] as String?,
      medicationTime: map['medication_time'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'recorded_by': recordedBy,
      'meal_date': mealDate,
      'meal_type': mealType,
      'time_served': timeServed,
      'food_description': foodDescription,
      'amount_eaten': amountEaten,
      'photo_path': photoPath,
      'medication_given': medicationGiven ? 1 : 0,
      'medication_name': medicationName,
      'medication_time': medicationTime,
    };
  }

  @override
  List<Object?> get props => [id, recordedBy, mealDate, mealType];
}
