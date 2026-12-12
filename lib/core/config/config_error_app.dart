import 'package:material_ui/material_ui.dart';

/// A plain app shown instead of [ParallaxApp] when config keys are empty.
///
/// It is for the developer, not the merchant: it names the missing keys and
/// the command that supplies them. It uses the default theme on purpose, so
/// it depends on nothing that might also be broken.
class ConfigErrorApp extends StatelessWidget {
  /// Creates the error app for the empty [missingKeys].
  const ConfigErrorApp({super.key, required this.missingKeys});

  /// Names of the config keys that were empty.
  final List<String> missingKeys;

  /// The command a developer runs to supply the config.
  static const String runCommand =
      'flutter run --dart-define-from-file=config/dev.json';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'App config is missing',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Text('These keys are empty: ${missingKeys.join(', ')}.'),
                const SizedBox(height: 16),
                const Text(
                  'Copy config/dev.example.json to config/dev.json, fill in '
                  'the values, then run:',
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  runCommand,
                  style: TextStyle(fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
