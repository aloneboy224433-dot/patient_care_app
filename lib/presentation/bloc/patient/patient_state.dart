part of 'patient_bloc.dart';

abstract class PatientState extends Equatable {
  const PatientState();

  @override
  List<Object?> get props => [];
}

class PatientInitial extends PatientState {}

class PatientLoading extends PatientState {}

class PatientLoaded extends PatientState {
  final PatientModel? patient;

  const PatientLoaded({this.patient});

  @override
  List<Object?> get props => [patient];
}

class DashboardLoaded extends PatientState {
  final Map<String, int> vitalsCounts;
  final int mealsCount;
  final int hygieneCount;
  final int toiletingCount;
  final int exerciseCount;
  final List<AuditLogModel> recentLogs;

  const DashboardLoaded({
    required this.vitalsCounts,
    required this.mealsCount,
    required this.hygieneCount,
    required this.toiletingCount,
    required this.exerciseCount,
    required this.recentLogs,
  });

  @override
  List<Object?> get props => [
        vitalsCounts,
        mealsCount,
        hygieneCount,
        toiletingCount,
        exerciseCount,
        recentLogs,
      ];
}

class HistoryLoaded extends PatientState {
  final List<VitalsModel> vitals;
  final List<MealModel> meals;
  final List<HygieneModel> hygiene;
  final List<ToiletingModel> toileting;
  final List<ExerciseModel> exercises;

  const HistoryLoaded({
    required this.vitals,
    required this.meals,
    required this.hygiene,
    required this.toileting,
    required this.exercises,
  });

  @override
  List<Object?> get props => [
        vitals,
        meals,
        hygiene,
        toileting,
        exercises,
      ];
}

class PatientError extends PatientState {
  final String message;

  const PatientError(this.message);

  @override
  List<Object?> get props => [message];
}
