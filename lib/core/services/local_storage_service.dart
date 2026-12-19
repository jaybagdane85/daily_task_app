import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../data/models/user_model.dart';
import 'auth_store.dart';

class LocalStorageService implements AccountStore {
  final _secure = Get.find<FlutterSecureStorage>();
  static const _accounts = 'taskflow_accounts_v1';
  @override
  Future<List<UserModel>> accounts() async {
    try {
      final raw = await _secure.read(key: _accounts);
      if (raw == null) return [];
      return (jsonDecode(raw) as List)
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveAccounts(List<UserModel> v) => _secure.write(
    key: _accounts,
    value: jsonEncode(v.map((e) => e.toJson()).toList()),
  );
}
