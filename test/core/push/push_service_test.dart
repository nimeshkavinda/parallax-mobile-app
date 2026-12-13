import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/push/push_service.dart';

import '../../helpers/memory_store.dart';

class _Messaging extends Mock implements FirebaseMessaging {}

class _Notifications extends Mock implements FlutterLocalNotificationsPlugin {}

const _statusData = {
  'type': 'order_status',
  'orderId': 'CFC0060300',
  'status': 'Delivered',
  'merchantId': 'MC-0002',
};

const _statusPush = RemoteMessage(
  data: _statusData,
  notification: RemoteNotification(
    title: 'Order status updated',
    body: 'Order CFC0060300 is now Delivered.',
  ),
);

NotificationSettings _settings(AuthorizationStatus status) =>
    NotificationSettings(
      alert: AppleNotificationSetting.enabled,
      announcement: AppleNotificationSetting.notSupported,
      authorizationStatus: status,
      badge: AppleNotificationSetting.enabled,
      carPlay: AppleNotificationSetting.notSupported,
      lockScreen: AppleNotificationSetting.enabled,
      notificationCenter: AppleNotificationSetting.enabled,
      showPreviews: AppleShowPreviewSetting.always,
      timeSensitive: AppleNotificationSetting.notSupported,
      criticalAlert: AppleNotificationSetting.notSupported,
      sound: AppleNotificationSetting.enabled,
      providesAppNotificationSettings: AppleNotificationSetting.notSupported,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(const InitializationSettings());
  });

  late _Messaging messaging;
  late _Notifications notifications;
  late StreamController<RemoteMessage> foreground;
  late StreamController<RemoteMessage> opened;
  late MemoryStore store;
  late List<String> openedOrders;
  late List<String> deliveries;

  PushService service({bool available = true}) => PushService(
    onUpdate: (update) async => deliveries.add(update.id),
    messaging: messaging,
    notifications: notifications,
    foregroundMessages: foreground.stream,
    openedMessages: opened.stream,
    store: store,
    isAvailable: () => available,
  );

  setUp(() {
    messaging = _Messaging();
    notifications = _Notifications();
    foreground = StreamController<RemoteMessage>();
    opened = StreamController<RemoteMessage>();
    store = MemoryStore();
    openedOrders = [];
    deliveries = [];
    when(
      () => notifications.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async => true);
    when(() => notifications.getNotificationAppLaunchDetails())
        .thenAnswer((_) async => const NotificationAppLaunchDetails(false));
    when(
      () => notifications.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        notificationDetails: any(named: 'notificationDetails'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});
    when(() => messaging.getInitialMessage()).thenAnswer((_) async => null);
    when(() => messaging.subscribeToTopic(any())).thenAnswer((_) async {});
    when(() => messaging.unsubscribeFromTopic(any())).thenAnswer((_) async {});
  });

  tearDown(() {
    // Not awaited: close never completes on a stream nobody listened to.
    unawaited(foreground.close());
    unawaited(opened.close());
  });

  test(
    'launch, foreground and background taps forward the FCM delivery ID',
    () async {
      const message = RemoteMessage(messageId: 'delivery', data: _statusData);
      when(() => messaging.getInitialMessage())
          .thenAnswer((_) async => message);
      final push = service();
      await push.start(onOpenOrder: openedOrders.add);
      expect(deliveries, ['delivery']);
      foreground.add(message);
      await pumpEventQueue();
      expect(deliveries, ['delivery', 'delivery']);
      opened.add(message);
      opened.add(const RemoteMessage(data: {'type': 'promo'}));
      await pumpEventQueue();
      expect(deliveries, ['delivery', 'delivery', 'delivery']);
      expect(openedOrders, ['CFC0060300', 'CFC0060300']);
      await push.dispose();
    },
  );

  group('tap routing', () {
    test('a tap on a background push opens its order', () async {
      final push = service();
      await push.start(onOpenOrder: openedOrders.add);

      opened.add(_statusPush);
      await pumpEventQueue();

      expect(openedOrders, ['CFC0060300']);
      await push.dispose();
    });

    test('the push that launched a killed app opens its order', () async {
      when(() => messaging.getInitialMessage())
          .thenAnswer((_) async => _statusPush);

      await service().start(onOpenOrder: openedOrders.add);

      expect(openedOrders, ['CFC0060300']);
    });

    test('a tap on a shown notification opens its order', () async {
      await service().start(onOpenOrder: openedOrders.add);
      final onTap =
          verify(
                () => notifications.initialize(
                  settings: any(named: 'settings'),
                  onDidReceiveNotificationResponse: captureAny(
                    named: 'onDidReceiveNotificationResponse',
                  ),
                ),
              ).captured.single
              as DidReceiveNotificationResponseCallback;

      onTap(
        const NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: 'CFC0060300',
        ),
      );

      expect(openedOrders, ['CFC0060300']);
    });

    test('a push without an order is ignored', () async {
      await service().start(onOpenOrder: openedOrders.add);

      opened.add(const RemoteMessage(data: {'type': 'promo'}));
      await pumpEventQueue();

      expect(openedOrders, isEmpty);
    });
  });

  test('a push in the foreground is shown as a notification', () async {
    await service().start(onOpenOrder: openedOrders.add);

    foreground.add(_statusPush);
    await pumpEventQueue();

    verify(
      () => notifications.show(
        id: any(named: 'id'),
        title: 'Order status updated',
        body: 'Order CFC0060300 is now Delivered.',
        notificationDetails: any(named: 'notificationDetails'),
        payload: 'CFC0060300',
      ),
    ).called(1);
    expect(openedOrders, isEmpty);
  });

  group('topics', () {
    test('subscribe and unsubscribe use the merchant topic', () async {
      final push = service();

      await push.setMerchant('MC-0002');
      await push.setMerchant(null);

      verifyInOrder([
        () => messaging.subscribeToTopic('merchant-MC-0002'),
        () => messaging.unsubscribeFromTopic('merchant-MC-0002'),
      ]);
    });

    test('a signed-out restart clears a memory-only subscription', () async {
      await service().setMerchant('MC-0002');
      await store.clearCache();
      await service().setMerchant(null);
      await service().setMerchant(null);

      verify(() => messaging.unsubscribeFromTopic('merchant-MC-0002'))
          .called(1);
    });

    test(
      'a failed logout is retried before joining a different topic',
      () async {
        await service().setMerchant('MC-0002');
        when(() => messaging.unsubscribeFromTopic(any()))
            .thenThrow(Exception('offline'));
        await service().setMerchant(null);

        when(() => messaging.unsubscribeFromTopic(any()))
            .thenAnswer((_) async {});
        await service().setMerchant('MC-0003');

        verifyInOrder([
          () => messaging.unsubscribeFromTopic('merchant-MC-0002'),
          () => messaging.unsubscribeFromTopic('merchant-MC-0002'),
          () => messaging.subscribeToTopic('merchant-MC-0003'),
        ]);
      },
    );

    test('a failed subscribe is swallowed', () async {
      when(() => messaging.subscribeToTopic(any()))
          .thenThrow(Exception('subscribe failed'));

      await expectLater(service().setMerchant('MC-0002'), completes);
    });
  });

  group('requestPermissionOnce', () {
    test('reports a denial once and never asks again', () async {
      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.denied));
      final push = service();

      expect(await push.requestPermissionOnce(), isTrue);
      expect(await push.requestPermissionOnce(), isFalse);
      verify(() => messaging.requestPermission()).called(1);
    });

    test('a permanent denial reports once across launches', () async {
      when(() => messaging.requestPermission()).thenAnswer(
        (_) async => _settings(AuthorizationStatus.deniedPermanently),
      );

      expect(await service().requestPermissionOnce(), isTrue);
      expect(await service().requestPermissionOnce(), isFalse);
      verify(() => messaging.requestPermission()).called(1);
    });

    test('a failed request can retry on the next login', () async {
      when(() => messaging.requestPermission()).thenThrow(Exception('busy'));
      expect(await service().requestPermissionOnce(), isFalse);

      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.denied));
      expect(await service().requestPermissionOnce(), isTrue);
      verify(() => messaging.requestPermission()).called(2);
    });

    test('a grant reports nothing', () async {
      when(() => messaging.requestPermission())
          .thenAnswer((_) async => _settings(AuthorizationStatus.authorized));

      expect(await service().requestPermissionOnce(), isFalse);
    });
  });

  test('without Firebase nothing touches the platform', () async {
    final push = service(available: false);

    await push.start(onOpenOrder: openedOrders.add);
    await push.setMerchant('MC-0002');
    expect(await push.requestPermissionOnce(), isFalse);

    verifyZeroInteractions(messaging);
    verifyZeroInteractions(notifications);
  });

  test('openNotificationSettings calls the platform channel', () async {
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(PushService.settingsChannelName),
          (call) async {
            calls.add(call.method);
            return null;
          },
        );

    await service().openNotificationSettings();

    expect(calls, ['open']);
  });
}
