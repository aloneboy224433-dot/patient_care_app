class AppConstants {
  static const String appName = 'Patient Care System';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'patient_care.db';
  static const int databaseVersion = 1;

  // User Roles
  static const String roleNurse = 'nurse';
  static const String roleSupervisor = 'supervisor';

  // Shifts
  static const String shiftDay = 'day';
  static const String shiftNight = 'night';

  // Meal Types
  static const String mealBreakfast = 'breakfast';
  static const String mealLunch = 'lunch';
  static const String mealDinner = 'dinner';

  // Default Patient
  static const String defaultPatientName = 'Patient Name';
  static const String defaultRoomNumber = '101';
  static const String defaultDiagnosis = 'Diabetes Type 2';

  // Notification Channel
  static const String notificationChannelId = 'patient_care_channel';
  static const String notificationChannelName = 'Patient Care Notifications';
  static const String notificationChannelDesc = 'Reminders for patient care tasks';
}
