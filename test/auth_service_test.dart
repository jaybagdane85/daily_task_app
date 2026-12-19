import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_list_app/core/services/auth_service.dart';
import 'package:to_do_list_app/core/services/auth_store.dart';
import 'package:to_do_list_app/data/models/user_model.dart';

class _MemoryAccounts implements AccountStore {
  final List<UserModel> data = [];

  @override
  Future<List<UserModel>> accounts() async => List.of(data);

  @override
  Future<void> saveAccounts(List<UserModel> users) async {
    data
      ..clear()
      ..addAll(users);
  }
}

class _MemorySession implements AuthSessionStore {
  String? accountId;

  @override
  Future<void> save(UserModel user) async => accountId = user.id;

  @override
  Future<String?> read() async => accountId;

  @override
  Future<void> clear() async => accountId = null;
}

void main() {
  late _MemoryAccounts accounts;
  late _MemorySession session;
  late AuthService auth;

  const password = 'StrongPass9';

  setUp(() {
    accounts = _MemoryAccounts();
    session = _MemorySession();
    auth = AuthService(storage: accounts, session: session);
  });

  test(
    'registers and logs in by name and password, preserving session',
    () async {
      await auth.register('Riley Example', 'riley@example.test', password);

      final user = await auth.login('Riley Example', password, true);
      expect(user, isNotNull);
      expect(user!.email, 'riley@example.test');
      expect(user.passwordHash, isNot(password));
      expect(await auth.restore(), user);
      expect(await auth.login('Riley Example', 'WrongPass9', false), isNull);
      await auth.logout();
      expect(await auth.restore(), isNull);
    },
  );

  test(
    'rejects duplicate email case-insensitively without replacing account',
    () async {
      await auth.register('Riley Example', 'riley@example.test', password);
      final originalId = accounts.data.single.id;

      await expectLater(
        auth.register('Another Name', 'RILEY@example.test', password),
        throwsA(isA<Exception>()),
      );
      expect(accounts.data, hasLength(1));
      expect(accounts.data.single.id, originalId);
    },
  );

  test('updates only the explicitly selected account password', () async {
    await auth.register('Riley Example', 'riley@example.test', password);
    await auth.register('Casey Example', 'casey@example.test', password);
    final chosen = accounts.data.first;

    expect(
      await auth.resetPasswordForAccount('unknown-id', 'UpdatedPass8'),
      false,
    );
    expect(await auth.resetPasswordForAccount(chosen.id, 'UpdatedPass8'), true);
    expect(await auth.login(chosen.fullName, password, false), isNull);
    expect(await auth.login(chosen.fullName, 'UpdatedPass8', false), isNotNull);
    expect(await auth.login('Casey Example', password, false), isNotNull);
  });

  test('loads legacy account records without an email field', () {
    final legacy = UserModel.fromJson({
      'id': 'legacy-id',
      'fullName': 'Legacy User',
      'username': 'legacy-user',
      'passwordHash': 'hash',
      'passwordSalt': 'salt',
      'recoveryPinHash': 'recovery-hash',
      'recoveryPinSalt': 'recovery-salt',
      'createdAt': '2020-01-01T00:00:00.000',
    });
    expect(legacy.email, isNull);
    expect(legacy.username, 'legacy-user');
  });
}
