import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _keyPinHash = 'pin_hash';
  static const _keyPinSalt = 'pin_salt';
  static const _keyMonthlyBudget = 'monthly_budget';

  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> savePinCredentials({
    required String hash,
    required String salt,
  }) async {
    await _storage.write(key: _keyPinHash, value: hash);
    await _storage.write(key: _keyPinSalt, value: salt);
  }

  Future<Map<String, String?>> getPinCredentials() async {
    final hash = await _storage.read(key: _keyPinHash);
    final salt = await _storage.read(key: _keyPinSalt);
    return {'hash': hash, 'salt': salt};
  }

  Future<bool> hasPin() async {
    final hash = await _storage.read(key: _keyPinHash);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> saveMonthlyBudget(double amount) async {
    await _storage.write(key: _keyMonthlyBudget, value: amount.toString());
  }

  Future<double> getMonthlyBudget() async {
    final val = await _storage.read(key: _keyMonthlyBudget);
    return double.tryParse(val ?? '') ?? 500000.0;
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}