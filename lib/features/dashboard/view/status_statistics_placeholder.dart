import 'package:material_ui/material_ui.dart';

/// Placeholder body for `/dashboard/status`, opened by "show details" on
/// the Dashboard.
class StatusStatisticsPlaceholder extends StatelessWidget {
  /// Creates the placeholder.
  const StatusStatisticsPlaceholder({super.key});

  /// The centered title.
  static const String title = 'Status Statistics';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
