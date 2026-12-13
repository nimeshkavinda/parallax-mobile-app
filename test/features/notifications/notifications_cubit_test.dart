import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/local_store.dart';
import 'package:parallax_mobile_app/core/push/status_update.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:parallax_mobile_app/features/notifications/data/notifications_repository.dart';

import '../../helpers/memory_store.dart';

StatusUpdate update(int id, {String merchant = 'A'}) =>
    StatusUpdate.fromMessage(
      RemoteMessage(
        messageId: '$id',
        sentTime: DateTime.utc(2026, 12, 13, 10, id),
        data: {
          'type': 'order_status',
          'merchantId': merchant,
          'orderId': 'order',
          'status': 'Delivered',
        },
      ),
    )!;

Matcher inbox(int unread, List<String> ids) => isA<Ok<Inbox>>()
    .having((result) => result.value.unread, 'unread', unread)
    .having(
      (result) => result.value.updates.map((entry) => entry.id),
      'newest first',
      ids,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemoryStore store;
  late NotificationsRepository repository;
  setUp(() {
    store = MemoryStore();
    repository = NotificationsRepository(store);
  });

  blocTest<NotificationsCubit, Result<Inbox>>(
    'combines foreground and background deliveries, ignores a repeated tap and persists clearing',
    build: () => NotificationsCubit(repository),
    act: (cubit) async {
      await cubit.setMerchant('A');
      await cubit.receive(update(2));
      await NotificationsRepository(store).save(update(1));
      await cubit.refresh();
      await cubit.refresh(markRead: true);
      await cubit.receive(update(2));
    },
    expect: () => [
      inbox(0, []),
      inbox(1, ['2']),
      inbox(2, ['2', '1']),
      inbox(0, ['2', '1']),
      inbox(0, ['2', '1']),
    ],
    verify: (_) async =>
        expect(await repository.load('A'), inbox(0, ['2', '1'])),
  );

  blocTest<NotificationsCubit, Result<Inbox>>(
    'keeps the newest 50 across a burst of 51 distinct deliveries',
    build: () => NotificationsCubit(repository),
    act: (cubit) async {
      await cubit.setMerchant('A');
      await Future.wait(List.generate(51, (id) => cubit.receive(update(id))));
    },
    verify: (cubit) =>
        expect(cubit.state, inbox(51, List.generate(50, (i) => '${50 - i}'))),
  );

  test(
    'foreign and post-logout deliveries cannot populate another session',
    () async {
      await repository.load('A');
      await repository.save(update(1, merchant: 'B'));
      expect(await repository.load('A'), inbox(0, []));
      await repository.save(update(2));
      await store.clearCache();
      await repository.save(update(3));
      expect(store.cache, isNot(contains(LocalStore.inbox)));
      expect(await repository.load('B'), inbox(0, []));
    },
  );

  test(
    'a failed write returns a failure and the next delivery still works',
    () async {
      await repository.load('A');
      store.failCacheWrite = true;
      expect(await repository.save(update(1)), isA<Err<Inbox>>());
      store.failCacheWrite = false;
      expect(await repository.save(update(2)), inbox(1, ['2']));
    },
  );
}
