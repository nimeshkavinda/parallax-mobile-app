/// The app theme, built once from the design tokens in DESIGN.md.
///
/// Widgets read colors, text styles and radii from here and never hold
/// their own.
library;

import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

const Color _brandBlue = Color(0xFF1E73BE);
const Color _accent = Color(0xFF42BFEC);
const Color _inkPrimary = Color(0xFF000000);
const Color _white = Color(0xFFFFFFFF);

/// Builds the light theme: Material 3, Inter, DESIGN.md colors and type.
///
/// Text style slots map to DESIGN.md typography as follows:
/// `headlineSmall` stat-value, `titleLarge` app-title, `titleMedium`
/// screen-title, `titleSmall` card-title, `bodyLarge` stat-label,
/// `bodyMedium` body, `bodySmall` caption, `labelLarge` button,
/// `labelSmall` footer. Stat-value-sm, the Finance Statistics values, has
/// no slot of its own: it is `titleLarge` at weight 800.
ThemeData buildAppTheme() {
  const colors = AppColors.light;

  final colorScheme = ColorScheme.light(
    primary: _brandBlue,
    onPrimary: _white,
    secondary: _accent,
    onSecondary: _white,
    error: AppColors.light.danger,
    onError: _white,
    surface: _white,
    onSurface: _inkPrimary,
    onSurfaceVariant: AppColors.light.inkMuted,
  );

  const textTheme = TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
    titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
  );

  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: colorScheme,
    scaffoldBackgroundColor: _white,
    extensions: const [colors],
  );

  final appliedText = base.textTheme
      .merge(textTheme)
      .apply(
        fontFamily: 'Inter',
        bodyColor: _inkPrimary,
        displayColor: _inkPrimary,
      );

  UnderlineInputBorder underline(Color color, [double width = 1]) =>
      UnderlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: appliedText,
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: appliedText.bodyMedium?.copyWith(color: colors.inkHint),
      errorStyle: appliedText.bodySmall?.copyWith(color: colors.danger),
      prefixIconColor: colors.inkMuted,
      suffixIconColor: colors.inkMuted,
      enabledBorder: underline(colors.lineInput),
      focusedBorder: underline(_brandBlue, 2),
      errorBorder: underline(colors.danger),
      focusedErrorBorder: underline(colors.danger, 2),
      border: underline(colors.lineInput),
    ),
    checkboxTheme: CheckboxThemeData(
      side: BorderSide(color: colors.inkMuted, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? _brandBlue : _white,
      ),
      checkColor: const WidgetStatePropertyAll(_white),
    ),
  );
}
