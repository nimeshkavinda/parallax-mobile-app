import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores credentials separately from disposable merchant data.
class LocalStore {
  /// Creates the device store without opening any files.
  const LocalStore();

  static const _secure = FlutterSecureStorage();
  static const _session = 'merchantSession';

  /// Notification history for the active merchant.
  static const inbox = 'inbox';

  /// Cached statistics for the active merchant.
  static const dashboard = 'dashboard';

  /// Reads the encrypted record.
  Future<String?> readSession() => _secure.read(key: _session);

  /// Replaces the token and profile together.
  Future<void> saveSession(String record) =>
      _secure.write(key: _session, value: record);

  /// Removes the encrypted record.
  Future<void> deleteSession() => _secure.delete(key: _session);

  /// Reads the cached text saved under [key], or null when there is none.
  Future<String?> readCache(String key) =>
      SharedPreferencesAsync().getString(key);

  /// Saves [value] under [key], replacing what was there.
  Future<void> writeCache(String key, String value) =>
      SharedPreferencesAsync().setString(key, value);

  /// Removes only this merchant's cached data.
  Future<void> clearCache() =>
      SharedPreferencesAsync().clear(allowList: {inbox, dashboard});

  Future<File> _marker() async {
    final directory = await getApplicationSupportDirectory();
    return File('${directory.path}/logout-pending');
  }

  /// Treats even an interrupted marker write as a pending logout.
  Future<bool> logoutPending() async {
    try {
      await (await _marker()).readAsBytes();
      return true;
    } on PathNotFoundException {
      return false;
    }
  }

  /// Flushes the logout decision independently of the credential store.
  Future<void> markLogout() async {
    await (await _marker()).writeAsString('pending', flush: true);
  }

  /// Allows another remembered login after cleanup succeeds.
  Future<void> finishLogout() async {
    await (await _marker()).delete();
  }
}
