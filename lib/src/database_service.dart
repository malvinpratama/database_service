import 'dart:convert';

import 'package:encrypt_utils/encrypt_utils.dart';
import 'dart:math';

import 'package:shared/shared.dart';

@LazySingleton()
class DatabaseService {
  @visibleForTesting
  SharedPreferences? prefs;
  static const phraseKey = '_aes_phrase';
  @visibleForTesting
  String? phrase;

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    phrase = prefs?.getString(phraseKey);
    if (phrase == null) {
      // Generate random phrase jika belum ada
      phrase = _generateRandomString(32);
      await prefs?.setString(phraseKey, phrase!);
    }
  }

  // Helper untuk generate random string
  String _generateRandomString(int length) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  Future<bool> setString(
    String key,
    String value, {
    bool secure = false,
  }) async {
    if (prefs == null) await init();
    if (secure && phrase == null) await init();
    String data = value;
    if (secure) {
      data = Aes256Helper.encrypt(text: value, passphrase: phrase!);
    }
    return prefs!.setString(key, data);
  }

  Future<String?> getString(String key, {bool secure = false}) async {
    if (prefs == null) await init();
    final data = prefs?.getString(key);
    if (data == null) return null;
    if (secure) {
      if (phrase == null) await init();
      if (phrase == null) return null; // Should not happen if init works
      try {
        final decodedBytes = base64.decode(data);
        final jsonString = jsonEncode(decodedBytes);
        return Aes256Helper.decrypt(encrypted: jsonString, passphrase: phrase!);
      } catch (_) {
        return null;
      }
    }
    return data;
  }

  Future<bool> setStringList(String key, List<String> value) async {
    if (prefs == null) await init();
    return prefs!.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    return prefs?.getStringList(key);
  }

  Future<bool> setInt(String key, int value) async {
    if (prefs == null) await init();
    return prefs!.setInt(key, value);
  }

  int? getInt(String key) {
    return prefs?.getInt(key);
  }

  Future<bool> setBool(String key, bool value) async {
    if (prefs == null) await init();
    return prefs!.setBool(key, value);
  }

  bool? getBool(String key) {
    return prefs?.getBool(key);
  }

  Future<bool> remove(String key) async {
    if (prefs == null) await init();
    return prefs!.remove(key);
  }

  Future<bool> clear() async {
    if (prefs == null) await init();
    phrase = null;
    return prefs!.clear();
  }
}
