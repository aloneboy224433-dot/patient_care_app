import '../../data/local/daos/patient_dao.dart';
import '../../data/models/patient_model.dart';

class PatientRepository {
  final PatientDao _patientDao = PatientDao();

  Future<PatientModel?> getPatient() async {
    return await _patientDao.getPatient();
  }

  Future<int> updatePatient(PatientModel patient) async {
    return await _patientDao.updatePatient(patient);
  }
}
