/// The dashboard feature: the first screen a signed-in merchant sees.
library;

import 'package:material_ui/material_ui.dart';

/// Placeholder body for `/dashboard`, shown inside the signed-in shell.
class DashboardPlaceholder extends StatelessWidget {
  /// Creates the placeholder.
  const DashboardPlaceholder({super.key});

  /// The centered title.
  static const String title = 'Dashboard';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
