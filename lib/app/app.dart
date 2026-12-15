import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/errors/app_failure.dart';
import '../core/errors/failure_message.dart';
import '../core/local_store.dart';
import '../core/network/api_client.dart';
import '../core/push/push_service.dart';
import '../features/auth/cubit/session_cubit.dart';
import '../features/auth/cubit/session_state.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/session_repository.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/data/status_statistics_repository.dart';
import '../features/notifications/cubit/notifications_cubit.dart';
import '../features/notifications/data/notifications_repository.dart';
import '../features/orders/data/export_repository.dart';
import '../features/orders/data/orders_repository.dart';
import '../features/tracking/data/tracking_repository.dart';
import 'order_links.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// Root widget: provides app-wide dependencies above the router.
///
/// Stateful so the API client, repositories, session and router are built
/// once in `initState` and survive rebuilds; rebuilding the router would
/// reset navigation.
class ParallaxApp extends StatefulWidget {
  /// Creates the app with a validated [config].
  const ParallaxApp({
    super.key,
    required this.config,
    this.apiClient,
    this.store = const LocalStore(),
    this.push,
  });

  /// Device storage shared by login, restore and logout.
  final LocalStore store;

  /// Validated app config, exposed through `RepositoryProvider<AppConfig>`.
  final AppConfig config;

  /// Replaces the API client, so tests run the whole app against a fake
  /// transport. Null in the real app, which builds one from [config].
  @visibleForTesting
  final ApiClient? apiClient;

  /// Replaces the push service, so tests can deliver taps without Firebase.
  /// Null in the real app, which builds one on [store].
  @visibleForTesting
  final PushService? push;

  @override
  State<ParallaxApp> createState() => _ParallaxAppState();
}

class _ParallaxAppState extends State<ParallaxApp> {
  late final AuthRepository _authRepository;
  late final DashboardRepository _dashboardRepository;
  late final StatusStatisticsRepository _statusStatisticsRepository;
  late final TrackingRepository _trackingRepository;
  late final OrdersRepository _ordersRepository;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final SessionRepository _repository;
  late final SessionCubit _session;
  late final PushService _push;
  late final NotificationsRepository _inbox;
  late final NotificationsCubit _notifications;
  late final AppLifecycleListener _lifecycle;
  final _links = OrderLinks();
  late final GoRouter _router;
  late final ThemeData _theme;

  @override
  void initState() {
    super.initState();
    final apiClient =
        widget.apiClient ?? ApiClient(baseUrl: widget.config.mockBaseUrl);
    _authRepository = AuthRepository(apiClient: apiClient);
    _repository = SessionRepository(apiClient: apiClient, store: widget.store);
    _dashboardRepository = DashboardRepository(
      apiClient: apiClient,
      store: widget.store,
    );
    _statusStatisticsRepository = StatusStatisticsRepository(
      apiClient: apiClient,
    );
    _trackingRepository = TrackingRepository(apiClient);
    _ordersRepository = OrdersRepository(
      apiClient: apiClient,
      firebaseReady: () => _repository.firebaseReady,
    );
    _inbox = NotificationsRepository(widget.store);
    _notifications = NotificationsCubit(_inbox);
    _lifecycle = AppLifecycleListener(onResume: _notifications.refresh);
    _push =
        widget.push ??
        PushService(
          store: widget.store,
          onUpdate: (update) {
            _ordersRepository.notePushedStatus(
              update.push.orderId,
              update.push.status,
            );
            return _notifications.receive(update);
          },
        );
    _session = SessionCubit(_repository, push: _push);
    apiClient.onExpired = _session.expire;
    _router = buildRouter(session: _session, links: _links);
    _theme = buildAppTheme();
    unawaited(
      _push.start(
        onOpenOrder: (orderId) =>
            _links.open(orderId, router: _router, session: _session.state),
      ),
    );
  }

  /// Asks for the notification permission on the first sign-in, and on a
  /// denial says once that status alerts are off.
  Future<void> _askForPushPermission() async {
    if (!await _push.requestPermissionOnce() || !mounted) return;
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(failureMessage(const PushPermissionDenied())),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: _push.openNotificationSettings,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _notifications.close();
    unawaited(_push.dispose());
    _router.dispose();
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<NotificationsRepository>.value(value: _inbox),
        RepositoryProvider<AppConfig>.value(value: widget.config),
        RepositoryProvider<SessionRepository>.value(value: _repository),
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<ExportRepository>.value(
          value: const ExportRepository(),
        ),
        RepositoryProvider<TrackingRepository>.value(
          value: _trackingRepository,
        ),
        RepositoryProvider<OrdersRepository>.value(value: _ordersRepository),
        RepositoryProvider<DashboardRepository>.value(
          value: _dashboardRepository,
        ),
        RepositoryProvider<StatusStatisticsRepository>.value(
          value: _statusStatisticsRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _session),
          BlocProvider.value(value: _notifications),
        ],
        child: MultiBlocListener(
          listeners: [
            // A login or logout re-runs the router's redirect.
            BlocListener<SessionCubit, SessionState>(
              listener: (context, state) {
                unawaited(
                  _notifications.setMerchant(
                    state is SessionSignedIn ? state.merchant.id : null,
                  ),
                );
                _router.refresh();
                if (state is SessionSignedOut) {
                  _ordersRepository.clearSessionData();
                }
                if (state case SessionSignedIn(warning: final warning?)) {
                  _messenger.currentState?.showSnackBar(
                    SnackBar(content: Text(failureMessage(warning))),
                  );
                }
              },
            ),
            BlocListener<SessionCubit, SessionState>(
              listenWhen: (previous, current) =>
                  previous is! SessionSignedIn && current is SessionSignedIn,
              listener: (context, state) => _askForPushPermission(),
            ),
          ],
          child: MaterialApp.router(
            scaffoldMessengerKey: _messenger,
            title: widget.config.merchantBrandName,
            debugShowCheckedModeBanner: false,
            theme: _theme,
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
