import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/network/api_client.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:parallax_mobile_app/features/notifications/data/notifications_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/order.dart';
import 'package:parallax_mobile_app/features/tracking/cubit/tracking_cubit.dart';
import 'package:parallax_mobile_app/features/tracking/data/parcel_route.dart';
import 'package:parallax_mobile_app/features/tracking/data/tracking_repository.dart';
import 'package:parallax_mobile_app/features/tracking/view/parcel_map.dart';
import 'package:parallax_mobile_app/features/tracking/view/tracking_screen.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/skeleton.dart';

class _Repository extends Mock implements TrackingRepository {}

const _order = Order(id: 'A', status: 'Delivered');
const _path = {
  'origin': 'Nugegoda',
  'destination': 'Colombo 01',
  'points': [
    [6, 79],
    [8, 81],
    [7, 78],
  ],
  'currentIndex': 1,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final route = ParcelRoute.fromJson(_path);
  final repository = _Repository();

  test('validates every coordinate and the parcel position', () {
    expect(route.toJson(), _path);
    for (final change in [
      {'currentIndex': -1},
      {'currentIndex': 3},
      {
        'points': [
          [6, 79],
        ],
      },
      {
        'points': [
          [6, 79],
          [91, 80],
        ],
      },
      {
        'points': [
          [6, 79],
          [8, 181],
        ],
      },
      {'origin': '  '},
    ]) {
      expect(
        () => ParcelRoute.fromJson({..._path, ...change}),
        throwsFormatException,
      );
    }
  });

  test(
    'the Orders example resolves every row and keeps the selected status',
    () async {
      final json = jsonDecode(
        File('postman/parallax-mock.postman_collection.json')
            .readAsStringSync(),
      );
      if (json case {'item': List<Object?> folders}) {
        final body = [
          for (final folder in folders)
            if (folder case {'name': 'Orders', 'item': List<Object?> requests})
              for (final request in requests)
                if (request case {
                  'request': {'url': {'raw': '{{baseUrl}}/orders'}},
                  'response': [{'body': String body}],
                })
                  body,
        ].single;
        if (jsonDecode(body) case {'orders': List<Object?> rows}) {
          final adapter = FakeHttpAdapter([
            for (final _ in rows) jsonResponse(200, body),
          ]);
          final client = ApiClient(
            baseUrl: 'https://mock.test',
            adapter: adapter,
          );
          final source = TrackingRepository(client);
          final messenger =
              TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
          const channel = MethodChannel('parallax/maps');
          messenger.setMockMethodCallHandler(
            channel,
            (call) async => call.method == 'hasKey',
          );
          addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
          var found = false;
          var missing = false;
          for (final row in rows) {
            if (row is! Map<String, Object?>) fail('Invalid row');
            final id = Order.fromJson(row).id;
            final result = await source.fetch(id, status: 'Delivered');
            if (result is! Ok<TrackingDetails>) fail('Missing order $id');
            final details = result.value;
            expect(details.order, Order(id: id, status: 'Delivered'));
            expect(details.hasMapsKey, row['route'] != null);
            expect(details.route?.toJson(), row['route']);
            if (id == 'CF0003034') {
              expect(details.route?.origin, 'Nugegoda');
              expect(details.route?.destination, 'Colombo 01');
              found = true;
            }
            if (details.route == null) missing = true;
          }
          expect(found && missing, isTrue);
          expect(
            adapter.requests.map((r) => r.options.path),
            everyElement('/orders'),
          );
          return;
        }
      }
      fail('Invalid collection');
    },
  );

  test('a missing Maps channel keeps the route for the card', () async {
    final body = jsonEncode({
      'orders': [
        {..._order.toJson(), 'route': _path},
      ],
    });
    final source = TrackingRepository(
      ApiClient(
        baseUrl: 'https://mock.test',
        adapter: FakeHttpAdapter([jsonResponse(200, body)]),
      ),
    );
    final result = await source.fetch('A');
    if (result is! Ok<TrackingDetails>) fail('No tracking details');
    expect(result.value.hasMapsKey, isFalse);
    expect(result.value.route?.toJson(), _path);
  });

  test('malformed data and offline requests are failures', () async {
    final adapter = FakeHttpAdapter([
      jsonResponse(
        200,
        '{"orders":[{"id":"A","status":"Delivered","route":{}}]}',
      ),
      offline,
    ]);
    final source = TrackingRepository(
      ApiClient(baseUrl: 'https://mock.test', adapter: adapter),
    );
    expect(
      await source.fetch('A'),
      const Err<TrackingDetails>(UnknownFailure()),
    );
    expect(
      await source.fetch('A'),
      const Err<TrackingDetails>(NetworkFailure()),
    );
  });

  for (final (name, path, enabled) in [
    ('with a route', route, true),
    ('without a route', null, false),
    ('without a Maps key', route, false),
  ]) {
    final details = (order: _order, route: path, hasMapsKey: enabled);
    blocTest<TrackingCubit, TrackingState>(
      'loads the card $name',
      build: () {
        when(() => repository.fetch('A')).thenAnswer((_) async => Ok(details));
        return TrackingCubit(repository, 'A');
      },
      act: (cubit) => cubit.load(),
      expect: () => [TrackingLoading(), TrackingLoaded(details)],
    );
  }

  blocTest<TrackingCubit, TrackingState>(
    'reports a failed load',
    build: () {
      when(() => repository.fetch('A'))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      return TrackingCubit(repository, 'A');
    },
    act: (cubit) => cubit.load(),
    expect: () => [TrackingLoading(), const TrackingFailed(NetworkFailure())],
  );

  testWidgets('Retry recovers to the cities and status without a key', (
    tester,
  ) async {
    final pending = Completer<Result<TrackingDetails>>();
    when(() => repository.fetch('A')).thenAnswer((_) => pending.future);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  NotificationsCubit(NotificationsRepository(MemoryStore())),
            ),
            BlocProvider(create: (_) => TrackingCubit(repository, 'A')..load()),
          ],
          child: const TrackingScreen(),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Loading tracking details'), findsOneWidget);
    expectVisibleSkeleton(tester);
    expect(find.byType(Card), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    pending.complete(const Err(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Loading tracking details'), findsNothing);
    expect(find.text("Can't load route."), findsOneWidget);
    when(() => repository.fetch('A')).thenAnswer(
      (_) async => Ok((order: _order, route: route, hasMapsKey: false)),
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('Nugegoda → Colombo 01'), findsOneWidget);
    expect(find.text('Map unavailable for this order.'), findsOneWidget);
    expect(find.byType(GoogleMap), findsNothing);
  });

  testWidgets('the camera bounds include bends and the current parcel', (
    tester,
  ) async {
    final map = ParcelMap(route);
    expect(route.points.every(map.bounds.contains), isTrue);
    final theme = buildAppTheme();
    await tester.pumpWidget(MaterialApp(theme: theme, home: const SizedBox()));
    final widget = map.build(tester.element(find.byType(SizedBox).last));
    if (widget is! GoogleMap) fail('No map');
    expect(widget.polylines.single.points, route.points);
    expect(widget.polylines.single.color, theme.colorScheme.primary);
    expect(widget.markers.single.position, route.points[1]);
  });
}
