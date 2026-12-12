import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// Root widget: provides app-wide dependencies above the router.
///
/// Stateful so the router is built once in `initState` and survives
/// rebuilds; rebuilding it would reset navigation.
class ParallaxApp extends StatefulWidget {
  /// Creates the app with a validated [config].
  const ParallaxApp({super.key, required this.config});

  /// Validated app config, exposed through `RepositoryProvider<AppConfig>`.
  final AppConfig config;

  @override
  State<ParallaxApp> createState() => _ParallaxAppState();
}

class _ParallaxAppState extends State<ParallaxApp> {
  late final GoRouter _router;
  late final ThemeData _theme;

  @override
  void initState() {
    super.initState();
    _router = buildRouter();
    _theme = buildAppTheme();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AppConfig>.value(
      value: widget.config,
      child: MaterialApp.router(
        title: widget.config.merchantBrandName,
        debugShowCheckedModeBanner: false,
        theme: _theme,
        routerConfig: _router,
      ),
    );
  }
}
