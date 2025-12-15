// lib/services/biometric_service.dart
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'biometric_token';
  static const String _enabledKey = 'biometric_enabled';

  /// Returns true if the device supports any biometric (fingerprint/face) or
  /// if the platform reports device-level support.
  static Future<bool> canCheckBiometrics() async {
    try {
      final can = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      return (can || supported);
    } catch (_) {
      return false;
    }
  }

  /// Try biometric authentication. We only pass `localizedReason` to keep
  /// compatibility across local_auth versions (some versions changed the API).
  static Future<bool> authenticate({String reason = 'Authenticate'}) async {
    try {
      // Keep call minimal: many local_auth versions accept localizedReason only.
      final didAuth = await _auth.authenticate(localizedReason: reason);
      return didAuth;
    } catch (e) {
      // If a runtime/platform error occurs, return false.
      return false;
    }
  }

  /// Save token securely (for biometric login).
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Read stored token.
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Remove stored token.
  static Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Enable / disable biometric login flag (stored as '1' or '0').
  static Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _enabledKey, value: enabled ? '1' : '0');
  }

  static Future<bool> isBiometricEnabled() async {
    final v = await _storage.read(key: _enabledKey);
    return v == '1';
  }

  /// Remove both keys.
  static Future<void> clearAll() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _enabledKey);
  }
}
