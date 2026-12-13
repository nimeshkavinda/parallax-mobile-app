import 'dart:convert';

import '../../../core/errors/app_failure.dart';
import '../../../core/local_store.dart';
import '../../../core/push/status_update.dart';
import '../../../core/result/result.dart';

/// The count can exceed the number of rows retained on disk.
typedef Inbox = ({List<StatusUpdate> updates, int unread});

/// Reads and updates one merchant's device history.
class NotificationsRepository {
  /// Shares the session's cache so logout removes the entire record.
  const NotificationsRepository(this._store);

  final LocalStore _store;

  /// Loads the inbox, creating it only for a signed-in merchant.
  Future<Result<Inbox>> load(String merchant, {bool markRead = false}) =>
      _update(merchant, markRead: markRead);

  /// Records a delivery only if its merchant still owns the inbox.
  Future<Result<Inbox>> save(StatusUpdate update) =>
      _update(update.push.merchantId, delivery: update);

  Future<Result<Inbox>> _update(
    String merchant, {
    StatusUpdate? delivery,
    bool markRead = false,
  }) async {
    try {
      return await LocalStore.withInboxLock(() async {
        final raw = await _store.readCache(LocalStore.inbox);
        final record = raw == null ? null : jsonDecode(raw);
        final updates = <StatusUpdate>[];
        var unread = 0;
        var changed = false;
        if (record
            case {
              'merchant': final String owner,
              'updates': final List<Object?> rows,
              'unread': final int count,
            }
            when owner == merchant && count >= 0) {
          for (final row in rows) {
            if (row is! Map<String, Object?>) throw const FormatException();
            final update = StatusUpdate.fromJson(row);
            if (update.push.merchantId != merchant) {
              throw const FormatException();
            }
            updates.add(update);
          }
          unread = count;
        } else if (delivery != null) {
          return const Ok<Inbox>((updates: [], unread: 0));
        } else {
          changed = true;
        }
        if (delivery != null &&
            !updates.any((entry) => entry.id == delivery.id)) {
          final index = updates.indexWhere(
            (entry) => !entry.time.isAfter(delivery.time),
          );
          updates.insert(index < 0 ? updates.length : index, delivery);
          if (updates.length > 50) updates.removeLast();
          if (updates.contains(delivery)) {
            unread++;
            changed = true;
          }
        }
        if (markRead && unread != 0) {
          unread = 0;
          changed = true;
        }
        if (changed) {
          await _store.writeCache(
            LocalStore.inbox,
            jsonEncode({
              'merchant': merchant,
              'unread': unread,
              'updates': updates,
            }),
          );
        }
        return Ok<Inbox>((updates: List.unmodifiable(updates), unread: unread));
      });
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }
}
