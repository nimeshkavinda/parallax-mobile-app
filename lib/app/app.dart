import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/errors/failure_message.dart';
import '../core/local_store.dart';
import '../core/network/api_client.dart';
import '../features/auth/cubit/session_cubit.dart';
import '../features/auth/cubit/session_state.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/session_repository.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/data/status_statistics_repository.dart';
import '../features/orders/data/export_repository.dart';
import '../features/orders/data/orders_repository.dart';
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
  });

  /// Device storage shared by login, restore and logout.
  final LocalStore store;

  /// Validated app config, exposed through `RepositoryProvider<AppConfig>`.
  final AppConfig config;

  /// Replaces the API client, so tests run the whole app against a fake
  /// transport. Null in the real app, which builds one from [config].
  @visibleForTesting
  final ApiClient? apiClient;

  @override
  State<ParallaxApp> createState() => _ParallaxAppState();
}

class _ParallaxAppState extends State<ParallaxApp> {
  late final AuthRepository _authRepository;
  late final DashboardRepository _dashboardRepository;
  late final StatusStatisticsRepository _statusStatisticsRepository;
  late final OrdersRepository _ordersRepository;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final SessionRepository _repository;
  late final SessionCubit _session;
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
    _ordersRepository = OrdersRepository(apiClient: apiClient);
    _session = SessionCubit(_repository);
    apiClient.onExpired = _session.expire;
    _router = buildRouter(session: _session);
    _theme = buildAppTheme();
  }

  @override
  void dispose() {
    _router.dispose();
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppConfig>.value(value: widget.config),
        RepositoryProvider<SessionRepository>.value(value: _repository),
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        RepositoryProvider<ExportRepository>.value(
          value: const ExportRepository(),
        ),
        RepositoryProvider<OrdersRepository>.value(value: _ordersRepository),
        RepositoryProvider<DashboardRepository>.value(
          value: _dashboardRepository,
        ),
        RepositoryProvider<StatusStatisticsRepository>.value(
          value: _statusStatisticsRepository,
        ),
      ],
      child: BlocProvider<SessionCubit>.value(
        value: _session,
        // A login or logout re-runs the router's redirect.
        child: BlocListener<SessionCubit, SessionState>(
          listener: (context, state) {
            _router.refresh();
            if (state is SessionSignedOut) {
              _ordersRepository.clearAddedRemarks();
            }
            if (state case SessionSignedIn(warning: final warning?)) {
              _messenger.currentState?.showSnackBar(
                SnackBar(content: Text(failureMessage(warning))),
              );
            }
          },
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
