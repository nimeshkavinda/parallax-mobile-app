/// The orders feature, reached from My Orders in the drawer.
library;

import 'package:material_ui/material_ui.dart';

/// Placeholder body for `/orders`, shown inside the signed-in shell.
class OrdersPlaceholder extends StatelessWidget {
  /// Creates the placeholder.
  const OrdersPlaceholder({super.key});

  /// The centered title.
  static const String title = 'My Orders';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
