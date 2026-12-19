import '../../data/models/user_model.dart';

abstract interface class AccountStore {
  Future<List<UserModel>> accounts();
  Future<void> saveAccounts(List<UserModel> users);
}

abstract interface class AuthSessionStore {
  Future<void> save(UserModel user);
  Future<String?> read();
  Future<void> clear();
}
