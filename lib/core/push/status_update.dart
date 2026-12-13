import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'status_push.dart';

/// One delivery, identified independently of the order it describes.
final class StatusUpdate {
  const StatusUpdate._(this.id, this.push, this.time);

  /// FCM delivery ID, shared by receipt and tap callbacks.
  final String id;

  /// The order change described by this delivery.
  final StatusPush push;

  /// Send time, falling back to receipt time if FCM omitted it.
  final DateTime time;

  /// Ignores unrelated and incomplete messages.
  static StatusUpdate? fromMessage(RemoteMessage message) {
    final push = StatusPush.fromData(message.data);
    if (push == null) return null;
    final sent = message.sentTime;
    final id =
        message.messageId ??
        jsonEncode([push.orderId, push.status, sent?.millisecondsSinceEpoch]);
    return StatusUpdate._(id, push, sent ?? DateTime.now());
  }

  /// Restores a delivery from the active merchant's cache.
  factory StatusUpdate.fromJson(Map<String, Object?> json) {
    final push = StatusPush.fromData(json);
    if (json case {'id': final String id, 'time': final int ms}
        when push != null) {
      return StatusUpdate._(id, push, DateTime.fromMillisecondsSinceEpoch(ms));
    }
    throw const FormatException();
  }

  /// Saves only the fields needed to display and reopen the order.
  Map<String, Object?> toJson() => {
    'id': id,
    'time': time.millisecondsSinceEpoch,
    'type': 'order_status',
    'orderId': push.orderId,
    'merchantId': push.merchantId,
    'status': push.status,
  };
}
