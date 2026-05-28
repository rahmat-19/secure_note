import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String pinKey = 'hashed_pin';
  static const String loginAttemptKey = 'login_attempt';

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();

    String hashedPin = sha256.convert(utf8.encode(pin)).toString();

    await prefs.setString(pinKey, hashedPin);
  }

  Future<bool> validatePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();

    String? savedPin = prefs.getString(pinKey);

    if (savedPin == null) {
      // Seed a fixed default PIN (hashed) so app has a known PIN on first run.
      // Default PIN: 3818
      String defaultHashed = sha256.convert(utf8.encode('3818')).toString();
      await prefs.setString(pinKey, defaultHashed);
      savedPin = defaultHashed;
    }

    String hashedPin = sha256.convert(utf8.encode(pin)).toString();

    return hashedPin == savedPin;
  }

  Future<void> saveLoginAttempt(int attempt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(loginAttemptKey, attempt);
  }

  Future<int> getLoginAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(loginAttemptKey) ?? 0;
  }

  Future<void> resetLoginAttempt() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(loginAttemptKey, 0);
  }
}
