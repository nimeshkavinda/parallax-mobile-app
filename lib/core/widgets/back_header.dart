import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';

/// The row under the app bar on pushed screens: a back chevron, the
/// screen title and an optional [trailing] action.
///
/// The chevron pops the router stack, back to the screen underneath.
class BackHeader extends StatelessWidget {
  /// Creates the header titled [title].
  const BackHeader({super.key, required this.title, this.trailing});

  /// The screen title, in the screen-title style.
  final String title;

  /// An action at the end of the row, such as a download button.
  final Widget? trailing;

  /// Semantic label and tooltip of the back button.
  static const String backLabel = 'Back';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
      child: Row(
        children: [
          IconButton(
            key: const Key('back-header-back'),
            tooltip: backLabel,
            icon: Icon(Icons.chevron_left, color: theme.colorScheme.onSurface),
            onPressed: () => context.pop(),
          ),
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          ?trailing,
        ],
      ),
    );
  }
}
