/// The auth feature restores the merchant session or asks for a new login.
///
/// The splash shows the brand slot until startup work completes, then
/// opens login or the dashboard. The login form reads `LoginCubit` state
/// and calls its methods. Neither view holds validation rules or makes network calls.
library;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/brand_slot.dart';
import '../../../core/widgets/powered_by_footer.dart';

/// Signature of the work the splash waits for before leaving.
typedef SplashStartup = Future<void> Function();

/// Launch screen with the brand slot.
///
/// It has no minimum duration: it goes to `/login` as soon as [startup]
/// completes.
class SplashScreen extends StatefulWidget {
  /// Creates the splash. [startup] defaults to a no-op.
  const SplashScreen({super.key, this.startup = _noStartup});

  /// Work to finish before leaving the splash.
  final SplashStartup startup;

  static Future<void> _noStartup() async {}

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await widget.startup();
    // The screen may be gone by the time startup finishes.
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s4),
          child: Column(
            children: [
              Expanded(child: Center(child: BrandSlot())),
              PoweredByFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
