import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLockService {
  AppLockService({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuth,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _localAuth = localAuth ?? LocalAuthentication();

  static const _pinSaltKey = 'app_lock.pin_salt';
  static const _pinHashKey = 'app_lock.pin_hash';
  static const _pausedAtKey = 'app_lock.paused_at';

  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  Future<bool> hasPin() async {
    final salt = await _storage.read(key: _pinSaltKey);
    final hash = await _storage.read(key: _pinHashKey);
    return salt != null && hash != null;
  }

  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
    final salt = base64UrlEncode(saltBytes);
    final hash = _hashPin(pin, salt);
    await _storage.write(key: _pinSaltKey, value: salt);
    await _storage.write(key: _pinHashKey, value: hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _pinSaltKey);
    final storedHash = await _storage.read(key: _pinHashKey);
    if (salt == null || storedHash == null) return false;
    return _hashPin(pin, salt) == storedHash;
  }

  Future<void> clearPin() async {
    await _storage.delete(key: _pinSaltKey);
    await _storage.delete(key: _pinHashKey);
  }

  Future<void> recordPausedAt(DateTime pausedAt) async {
    await _storage.write(
      key: _pausedAtKey,
      value: pausedAt.toUtc().millisecondsSinceEpoch.toString(),
    );
  }

  Future<bool> shouldLockAfterResume({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final pausedAt = await _storage.read(key: _pausedAtKey);
    if (pausedAt == null) return true;
    final milliseconds = int.tryParse(pausedAt);
    if (milliseconds == null) return true;
    final elapsed = DateTime.now().toUtc().difference(
      DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true),
    );
    return elapsed >= timeout;
  }

  Future<bool> isBiometricAvailable() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final isSupported = await _localAuth.isDeviceSupported();
    return canCheck || isSupported;
  }

  Future<bool> authenticateBiometric() async {
    return _localAuth.authenticate(
      localizedReason: 'ایپ کھولنے کے لیے fingerprint یا face verify کریں',
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
      ),
    );
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
}
