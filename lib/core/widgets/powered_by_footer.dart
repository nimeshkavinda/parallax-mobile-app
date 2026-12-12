import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// The centered "Powered by curfox.lk" footer text.
///
/// Always text, never a Curfox logo image.
class PoweredByFooter extends StatelessWidget {
  /// Creates the footer.
  const PoweredByFooter({super.key});

  /// The footer copy, with the Figma "Powerd" typo fixed (EXPERIENCE.md).
  static const String text = 'Powered by curfox.lk';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.extension<AppColors>()!.inkFooter,
      ),
    );
  }
}
