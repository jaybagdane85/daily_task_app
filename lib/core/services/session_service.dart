import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../data/models/user_model.dart';
import 'auth_store.dart';

class SessionService implements AuthSessionStore {
  final _s = Get.find<FlutterSecureStorage>();
  static const _key = 'taskflow_session';
  @override
  Future<void> save(UserModel u) => _s.write(key: _key, value: u.id);
  @override
  Future<String?> read() => _s.read(key: _key);
  @override
  Future<void> clear() => _s.delete(key: _key);
}
