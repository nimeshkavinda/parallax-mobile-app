import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radii.dart';
import '../../app/theme/app_spacing.dart';

/// Full-width primary button with the brand gradient and blue glow
/// (DESIGN.md button-primary).
///
/// Drawn 44dp tall in the Figma, it is 48dp here to meet the tap target
/// floor. A null [onPressed] disables it. [child] is the
/// button content, usually a label.
class GradientButton extends StatelessWidget {
  /// Creates the button.
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.busy = false,
  });

  /// Keeps progress visible while the button is disabled.
  final bool busy;

  /// Called on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// The button content, styled with `labelLarge` on the brand color.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.6,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: colors.brandGradient,
            borderRadius: AppRadii.sm,
            boxShadow: enabled ? colors.buttonShadow : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              borderRadius: AppRadii.sm,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTapTarget,
                  minWidth: double.infinity,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                      vertical: AppSpacing.s2,
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                      textAlign: TextAlign.center,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
