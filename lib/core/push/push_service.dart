/// Status pushes: topic subscription, the notification permission, showing
/// pushes that arrive while the app is open, and opening the order a tapped
/// push names.
///
/// This is the only code that listens to Firebase Messaging. Every path a tap
/// can take (app open, in the background, or killed) ends in the same
/// `onOpenOrder` callback, so routing is the same in all three.
library;

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../local_store.dart';
import 'status_push.dart';
import 'status_update.dart';

/// Called with the order ID of a tapped push.
typedef OpenOrder = void Function(String orderId);

/// Owns received pushes and the merchant topic.
///
/// Every method is safe to call when Firebase failed to start: it then does
/// nothing, and the app works without pushes. Failures are logged and never
/// thrown, so a push problem can't sign the merchant out or crash a screen.
class PushService {
  /// Forwards deliveries to the inbox independently of tray display and taps.
  PushService({
    this._onUpdate,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? notifications,
    Stream<RemoteMessage>? foregroundMessages,
    Stream<RemoteMessage>? openedMessages,
    this._store = const LocalStore(),
    bool Function()? isAvailable,
    this._settingsChannel = const MethodChannel(settingsChannelName),
  }) : _messagingOverride = messaging,
       _notificationsOverride = notifications,
       _foregroundOverride = foregroundMessages,
       _openedOverride = openedMessages,
       _isAvailable = isAvailable ?? _firebaseStarted;

  /// The Android notification channel status pushes use. The Cloud Function
  /// names the same channel.
  static const channel = AndroidNotificationChannel(
    'order_status',
    'Order status updates',
    description: 'A push when one of your orders changes status.',
    importance: Importance.high,
  );

  /// The platform channel `MainActivity` answers to open notification
  /// settings.
  static const settingsChannelName = 'parallax/notification_settings';

  /// Device flag set once the permission prompt has been shown.
  static const permissionAskedKey = 'pushPermissionAsked';

  final FirebaseMessaging? _messagingOverride;
  final FlutterLocalNotificationsPlugin? _notificationsOverride;
  final Stream<RemoteMessage>? _foregroundOverride;
  final Stream<RemoteMessage>? _openedOverride;
  final LocalStore _store;
  final Future<void> Function(StatusUpdate)? _onUpdate;
  final bool Function() _isAvailable;
  final MethodChannel _settingsChannel;

  final List<StreamSubscription<RemoteMessage>> _subscriptions = [];
  Future<void> _topicWork = Future.value();
  OpenOrder? _onOpenOrder;
  bool _started = false;

  static bool _firebaseStarted() => Firebase.apps.isNotEmpty;

  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  FlutterLocalNotificationsPlugin get _notifications =>
      _notificationsOverride ?? FlutterLocalNotificationsPlugin();

  /// Starts listening and replays the push that launched the app, if any.
  ///
  /// [onOpenOrder] receives the order ID of every tapped push. Calling
  /// `start` again does nothing.
  Future<void> start({required OpenOrder onOpenOrder}) async {
    if (_started || !_isAvailable()) return;
    _started = true;
    _onOpenOrder = onOpenOrder;

    try {
      await _notifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openOrder(response.payload),
      );
      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    } catch (_) {
      debugPrint('Local notifications setup failed.');
    }

    _subscriptions
      ..add(
        (_foregroundOverride ?? FirebaseMessaging.onMessage).listen(
          _showForeground,
        ),
      )
      ..add(
        (_openedOverride ?? FirebaseMessaging.onMessageOpenedApp).listen(
          _openMessage,
        ),
      );

    try {
      // A tap on a system-tray push while the app was killed.
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _openMessage(initial);
      // A tap on a notification this service showed, after the app died.
      final launch = await _notifications.getNotificationAppLaunchDetails();
      if (launch != null && launch.didNotificationLaunchApp) {
        _openOrder(launch.notificationResponse?.payload);
      }
    } catch (_) {
      debugPrint('Reading the launch notification failed.');
    }
  }

  static const _topicKey = 'pushMerchantTopic';

  /// Keeps only [merchantId]'s topic, or removes it when signed out.
  ///
  /// Serialize changes so a quick logout cannot overtake a pending login.
  /// Record the topic before subscribing because FCM can finish the operation
  /// after the app exits. A failed removal stays on disk for the next launch.
  Future<void> setMerchant(String? merchantId) {
    if (!_isAvailable()) return Future.value();
    final topic = merchantId == null ? '' : StatusPush.topicFor(merchantId);
    return _topicWork = _topicWork.then((_) async {
      try {
        final previous = await _store.readCache(_topicKey) ?? '';
        if (previous != topic) {
          if (previous.isNotEmpty) {
            await _messaging.unsubscribeFromTopic(previous);
          }
          await _store.writeCache(_topicKey, topic);
        }
        if (topic.isNotEmpty) await _messaging.subscribeToTopic(topic);
      } catch (error) {
        debugPrint('Push topic update failed (${error.runtimeType}).');
      }
    });
  }

  /// Asks for the notification permission the first time a merchant signs
  /// in on this device, and never again.
  ///
  /// Returns true only when that one prompt was denied, so the caller shows
  /// the "status alerts are off" message once. Android 12 and older grant
  /// the permission without a prompt.
  Future<bool> requestPermissionOnce() async {
    if (!_isAvailable()) return false;
    try {
      if (await _store.readCache(permissionAskedKey) != null) return false;
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        return false;
      }
      await _store.writeCache(permissionAskedKey, 'true');
      return settings.authorizationStatus == AuthorizationStatus.denied ||
          settings.authorizationStatus == AuthorizationStatus.deniedPermanently;
    } catch (_) {
      debugPrint('Notification permission request failed.');
      return false;
    }
  }

  /// Opens the system notification settings for this app.
  Future<void> openNotificationSettings() async {
    try {
      await _settingsChannel.invokeMethod<void>('open');
    } catch (_) {
      debugPrint('Opening notification settings failed.');
    }
  }

  /// Stops listening to incoming pushes.
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  /// Shows a push that arrived while the app is open. Android leaves those
  /// out of the tray, so the service shows its own notification.
  Future<void> _showForeground(RemoteMessage message) async {
    final update = StatusUpdate.fromMessage(message);
    if (update == null) return;
    unawaited(_onUpdate?.call(update));
    final push = update.push;
    try {
      await _notifications.show(
        // One notification per order: a newer status replaces the older.
        id: push.orderId.hashCode & 0x7fffffff,
        title: message.notification?.title ?? push.title,
        body: message.notification?.body ?? push.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: push.orderId,
      );
    } catch (_) {
      debugPrint('Showing the status push failed.');
    }
  }

  void _openMessage(RemoteMessage message) {
    final update = StatusUpdate.fromMessage(message);
    if (update == null) return;
    unawaited(_onUpdate?.call(update));
    _openOrder(update.push.orderId);
  }

  void _openOrder(String? orderId) {
    if (orderId == null || orderId.isEmpty) return;
    _onOpenOrder?.call(orderId);
  }
}
