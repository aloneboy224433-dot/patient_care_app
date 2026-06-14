import '../../data/local/daos/user_dao.dart';
import '../../data/models/user_model.dart';

class AuthRepository {
  final UserDao _userDao = UserDao();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<UserModel?> login(String username, String password, String role) async {
    final user = await _userDao.getUserByCredentials(username, password, role);
    if (user != null) {
      _currentUser = user;
    }
    return user;
  }

  void logout() {
    _currentUser = null;
  }

  bool get isLoggedIn => _currentUser != null;

  bool get isNurse => _currentUser?.role == 'nurse';

  bool get isSupervisor => _currentUser?.role == 'supervisor';
}
