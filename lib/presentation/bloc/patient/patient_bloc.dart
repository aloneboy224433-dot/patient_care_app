import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/patient_model.dart';
import '../../../data/models/vitals_model.dart';
import '../../../data/models/meal_model.dart';
import '../../../data/models/hygiene_model.dart';
import '../../../data/models/toileting_model.dart';
import '../../../data/models/exercise_model.dart';
import '../../../data/models/audit_log_model.dart';
import '../../../domain/repositories/patient_repository.dart';
import '../../../domain/repositories/vitals_repository.dart';
import '../../../domain/repositories/meal_repository.dart';
import '../../../domain/repositories/hygiene_repository.dart';
import '../../../domain/repositories/toileting_repository.dart';
import '../../../domain/repositories/exercise_repository.dart';
import '../../../domain/repositories/audit_repository.dart';
import '../../../core/utils/date_utils.dart';

part 'patient_event.dart';
part 'patient_state.dart';

class PatientBloc extends Bloc<PatientEvent, PatientState> {
  final PatientRepository _patientRepository = PatientRepository();
  final VitalsRepository _vitalsRepository = VitalsRepository();
  final MealRepository _mealRepository = MealRepository();
  final HygieneRepository _hygieneRepository = HygieneRepository();
  final ToiletingRepository _toiletingRepository = ToiletingRepository();
  final ExerciseRepository _exerciseRepository = ExerciseRepository();
  final AuditRepository _auditRepository = AuditRepository();

  PatientBloc() : super(PatientInitial()) {
    on<LoadPatientData>(_onLoadPatientData);
    on<LoadDashboardData>(_onLoadDashboardData);
    on<LoadHistoryData>(_onLoadHistoryData);
  }

  Future<void> _onLoadPatientData(
    LoadPatientData event,
    Emitter<PatientState> emit,
  ) async {
    emit(PatientLoading());

    try {
      final patient = await _patientRepository.getPatient();
      emit(PatientLoaded(patient: patient));
    } catch (e) {
      emit(PatientError('Failed to load patient data: ${e.toString()}'));
    }
  }

  Future<void> _onLoadDashboardData(
    LoadDashboardData event,
    Emitter<PatientState> emit,
  ) async {
    emit(PatientLoading());

    try {
      final today = AppDateUtils.getTodayString();

      final vitalsCounts = await _vitalsRepository.getVitalsCountByShift(today);
      final mealsCount = await _mealRepository.getMealsCountByDate(today);
      final hygieneCount = await _hygieneRepository.getHygieneCountByDate(today);
      final toiletingCount = await _toiletingRepository.getToiletingCountByDate(today);
      final exerciseCount = await _exerciseRepository.getExerciseCountByDate(today);
      final recentLogs = await _auditRepository.getRecentLogs(limit: 20);

      emit(DashboardLoaded(
        vitalsCounts: vitalsCounts,
        mealsCount: mealsCount,
        hygieneCount: hygieneCount,
        toiletingCount: toiletingCount,
        exerciseCount: exerciseCount,
        recentLogs: recentLogs,
      ));
    } catch (e) {
      emit(PatientError('Failed to load dashboard: ${e.toString()}'));
    }
  }

  Future<void> _onLoadHistoryData(
    LoadHistoryData event,
    Emitter<PatientState> emit,
  ) async {
    emit(PatientLoading());

    try {
      final vitals = await _vitalsRepository.getAllVitals(limit: 100);
      final meals = await _mealRepository.getAllMeals(limit: 100);
      final hygiene = await _hygieneRepository.getAllHygiene(limit: 100);
      final toileting = await _toiletingRepository.getAllToileting(limit: 100);
      final exercises = await _exerciseRepository.getAllExercises(limit: 100);

      emit(HistoryLoaded(
        vitals: vitals,
        meals: meals,
        hygiene: hygiene,
        toileting: toileting,
        exercises: exercises,
      ));
    } catch (e) {
      emit(PatientError('Failed to load history: ${e.toString()}'));
    }
  }
}
