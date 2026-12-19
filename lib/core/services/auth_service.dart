import 'dart:math';

import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/user_model.dart';
import '../utils/password_utils.dart';
import 'auth_store.dart';
import 'local_storage_service.dart';
import 'session_service.dart';

class AuthService {
  AuthService({AccountStore? storage, AuthSessionStore? session})
    : _db = storage ?? Get.find<LocalStorageService>(),
      _session = session ?? Get.find<SessionService>();

  final AccountStore _db;
  final AuthSessionStore _session;

  Future<void> register(String name, String email, String password) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) throw Exception('Enter your name.');
    if (!_validEmail(cleanEmail))
      throw Exception('Enter a valid email address.');
    if (!_strongPassword(password)) {
      throw Exception(
        'Use 8+ characters with uppercase, lowercase, and a number.',
      );
    }

    final users = await _db.accounts();
    if (users.any(
      (user) =>
          (user.email ?? user.username).trim().toLowerCase() == cleanEmail,
    )) {
      throw Exception('An account with this email already exists.');
    }

    final passwordSalt = PasswordUtils.salt();
    final recoverySalt = PasswordUtils.salt();
    final recoverySecret = List.generate(
      32,
      (_) => Random.secure().nextInt(256).toString(),
    ).join();
    users.add(
      UserModel(
        id: const Uuid().v4(),
        fullName: cleanName,
        // Keep the legacy username field populated for existing profile code.
        username: cleanEmail,
        email: cleanEmail,
        passwordSalt: passwordSalt,
        passwordHash: await PasswordUtils.hash(password, passwordSalt),
        recoveryPinSalt: recoverySalt,
        recoveryPinHash: await PasswordUtils.hash(recoverySecret, recoverySalt),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    await _db.saveAccounts(users);
  }

  Future<UserModel?> login(String name, String password, bool remember) async {
    final cleanName = name.trim().toLowerCase();
    if (cleanName.isEmpty || password.isEmpty) return null;
    final users = await _db.accounts();
    for (final user in users) {
      if (user.fullName.trim().toLowerCase() == cleanName &&
          await PasswordUtils.hash(password, user.passwordSalt) ==
              user.passwordHash) {
        await _session.save(user);
        return user;
      }
    }
    return null;
  }

  Future<List<UserModel>> recoveryAccounts() => _db.accounts();

  Future<bool> resetPasswordForAccount(
    String accountId,
    String password,
  ) async {
    if (!_strongPassword(password)) return false;
    final users = await _db.accounts();
    final index = users.indexWhere((user) => user.id == accountId);
    if (index < 0) return false;
    final old = users[index];
    final salt = PasswordUtils.salt();
    users[index] = UserModel(
      id: old.id,
      fullName: old.fullName,
      username: old.username,
      email: old.email,
      passwordSalt: salt,
      passwordHash: await PasswordUtils.hash(password, salt),
      recoveryPinSalt: old.recoveryPinSalt,
      recoveryPinHash: old.recoveryPinHash,
      createdAt: old.createdAt,
    );
    await _db.saveAccounts(users);
    return true;
  }

  Future<UserModel?> restore() async {
    final id = await _session.read();
    if (id == null) return null;
    for (final user in await _db.accounts()) {
      if (user.id == id) return user;
    }
    await _session.clear();
    return null;
  }

  Future<void> logout() => _session.clear();

  static bool _validEmail(String email) => RegExp(
    r'^[A-Z0-9.!#$%&\x27*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$',
    caseSensitive: false,
  ).hasMatch(email);

  static bool _strongPassword(String value) =>
      value.length >= 8 &&
      RegExp(r'[a-z]').hasMatch(value) &&
      RegExp(r'[A-Z]').hasMatch(value) &&
      RegExp(r'[0-9]').hasMatch(value);
}
