import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageHelper {
  SecureStorageHelper._();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _webFallbackPrefix = '_sec_';

  static Future<void> write({
    required String key,
    required String value,
  }) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      if (!kIsWeb) rethrow;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_webFallbackPrefix$key', value);
    }
  }

  static Future<String?> read({required String key}) async {
    try {
      final value = await _storage.read(key: key);
      if (value != null || !kIsWeb) return value;
    } catch (_) {
      if (!kIsWeb) rethrow;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_webFallbackPrefix$key');
  }

  static Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {
      if (!kIsWeb) rethrow;
    }
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_webFallbackPrefix$key');
    }
  }

  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (_) {
      if (!kIsWeb) rethrow;
    }
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith(_webFallbackPrefix))
          .toList();
      for (final k in keys) {
        await prefs.remove(k);
      }
    }
  }
}
