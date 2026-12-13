import 'package:material_ui/material_ui.dart';

/// Plain screen shown in place of a widget whose `build` threw in a release
/// build, so the merchant never sees the red error screen.
///
/// It avoids `Theme.of`, theme colors and `MaterialLocalizations`, because the failed
/// widget may sit anywhere in the tree, even above `MaterialApp`.
class FallbackErrorScreen extends StatelessWidget {
  /// Creates the fallback screen.
  const FallbackErrorScreen({super.key});

  /// The message shown to the merchant.
  static const String message =
      'Something went wrong on this screen. Close the app and open it again.';

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
