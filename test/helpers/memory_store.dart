import 'dart:async';

import 'package:parallax_mobile_app/core/local_store.dart';

/// Simulates disk state shared across app restarts.
class MemoryStore implements LocalStore {
  /// The saved session record, or null when nothing is saved.
  String? record;

  /// Whether a logout is recorded but not finished.
  bool pending = false;

  /// Makes [deleteSession] throw.
  bool failDelete = false;

  /// Makes [readSession] throw.
  bool failRead = false;

  /// Makes [saveSession] throw after any delay.
  bool failSave = false;

  /// True while [saveSession] waits on [write].
  bool saving = false;

  /// Holds [saveSession] open until a test completes it.
  Completer<void>? write;

  /// Cached merchant data that logout clears.
  final cache = <String, String>{};

  /// Makes [writeCache] throw.
  bool failCacheWrite = false;

  @override
  Future<void> clearCache() async {
    cache.remove(LocalStore.inbox);
    cache.remove(LocalStore.dashboard);
  }

  @override
  Future<String?> readCache(String key) async => cache[key];

  @override
  Future<void> writeCache(String key, String value) async {
    if (failCacheWrite) throw Exception();
    cache[key] = value;
  }

  @override
  Future<String?> readSession() async {
    if (failRead) throw Exception();
    return record;
  }

  @override
  Future<void> saveSession(String value) async {
    saving = true;
    await write?.future;
    saving = false;
    if (failSave) throw Exception();
    record = value;
  }

  @override
  Future<void> deleteSession() async {
    if (failDelete) throw Exception();
    record = null;
  }

  @override
  Future<bool> logoutPending() async => pending;

  @override
  Future<void> markLogout() async => pending = true;

  @override
  Future<void> finishLogout() async => pending = false;
}
