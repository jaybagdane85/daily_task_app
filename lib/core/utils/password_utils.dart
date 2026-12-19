import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

class PasswordUtils {
  static final _algo = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );
  static String salt() {
    final r = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  static Future<String> hash(String value, String salt) async {
    final k = await _algo.deriveKey(
      secretKey: SecretKey(utf8.encode(value)),
      nonce: base64Url.decode(salt),
    );
    return base64UrlEncode(await k.extractBytes());
  }
}
