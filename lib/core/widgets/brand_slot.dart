import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/app_colors.dart';
import '../config/app_config.dart';

/// The merchant brand slot: a bold wordmark of `MERCHANT_BRAND_NAME`.
///
/// The brief names no merchant, so the slot is configurable and the demo
/// shows a neutral text wordmark instead of a logo image (DESIGN.md
/// brand-slot). Every screen that shows the brand uses this one widget.
class BrandSlot extends StatelessWidget {
  /// Creates the brand slot. Reads [AppConfig] from the nearest
  /// `RepositoryProvider<AppConfig>`.
  const BrandSlot({super.key});

  /// DESIGN.md `brand-slot.max-height`.
  static const double maxHeight = 48;

  @override
  Widget build(BuildContext context) {
    final name = context.read<AppConfig>().merchantBrandName;
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;

    return Semantics(
      header: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: maxHeight),
        // Scales a long name down rather than letting it overflow.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            name,
            maxLines: 1,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.inkLogo,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
