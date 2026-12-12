import 'package:material_ui/material_ui.dart';

/// Design tokens Material's `ColorScheme` has no slot for (DESIGN.md).
///
/// Read with `Theme.of(context).extension<AppColors>()!`.
/// Widgets never hold hex values; they read them from here or `ColorScheme`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Creates the token set. The app uses [AppColors.light].
  const AppColors({
    required this.brandGradient,
    required this.buttonShadow,
    required this.cardShadow,
    required this.inkLogo,
    required this.inkSecondary,
    required this.inkMuted,
    required this.inkHint,
    required this.inkFooter,
    required this.lineInput,
    required this.surfacePage,
    required this.link,
    required this.linkSoft,
    required this.danger,
  });

  /// The only token set: DESIGN.md is light mode only.
  static const AppColors light = AppColors(
    brandGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF033D8C), Color(0xFF0598D1)],
    ),
    buttonShadow: [
      BoxShadow(color: Color(0x590598D1), offset: Offset(0, 4), blurRadius: 12),
    ],
    cardShadow: [
      BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 4),
    ],
    inkLogo: Color(0xFF16487D),
    inkSecondary: Color(0xFF6C6868),
    inkMuted: Color(0xFF606060),
    inkHint: Color(0xFFBDB7B7),
    inkFooter: Color(0xFF979797),
    lineInput: Color(0xFF666666),
    surfacePage: Color(0xFFF9FCFE),
    link: Color(0xFF7294EB),
    linkSoft: Color(0xFF6ACCF5),
    danger: Color(0xFFEA5455),
  );

  /// Brand gradient, navy to cyan. Used only on primary buttons.
  final Gradient brandGradient;

  /// Blue glow under the primary button (`elevation.button`).
  final List<BoxShadow> buttonShadow;

  /// Soft shadow under raised cards, tiles and rows (`elevation.card`).
  final List<BoxShadow> cardShadow;

  /// Wordmark color in the brand slot.
  final Color inkLogo;

  /// Secondary text, such as stat labels and the Remember me label.
  final Color inkSecondary;

  /// Muted text and input icons.
  final Color inkMuted;

  /// Input hint text. Below 3:1 contrast, so never for body or errors.
  final Color inkHint;

  /// "Powered by curfox.lk" footer text.
  final Color inkFooter;

  /// Text field underline.
  final Color lineInput;

  /// Page background behind signed-in screens. Login is plain white.
  final Color surfacePage;

  /// Link color, for example "Forgot password?".
  final Color link;

  /// Soft link color, for "show details" and "see more". Below 3:1
  /// contrast, so never for body text or errors.
  final Color linkSoft;

  /// Error text and the Cancelled badge.
  final Color danger;

  /// Returns a copy with the given tokens replaced.
  @override
  AppColors copyWith({
    Gradient? brandGradient,
    List<BoxShadow>? buttonShadow,
    List<BoxShadow>? cardShadow,
    Color? inkLogo,
    Color? inkSecondary,
    Color? inkMuted,
    Color? inkHint,
    Color? inkFooter,
    Color? lineInput,
    Color? surfacePage,
    Color? link,
    Color? linkSoft,
    Color? danger,
  }) {
    return AppColors(
      brandGradient: brandGradient ?? this.brandGradient,
      buttonShadow: buttonShadow ?? this.buttonShadow,
      cardShadow: cardShadow ?? this.cardShadow,
      inkLogo: inkLogo ?? this.inkLogo,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      inkHint: inkHint ?? this.inkHint,
      inkFooter: inkFooter ?? this.inkFooter,
      lineInput: lineInput ?? this.lineInput,
      surfacePage: surfacePage ?? this.surfacePage,
      link: link ?? this.link,
      linkSoft: linkSoft ?? this.linkSoft,
      danger: danger ?? this.danger,
    );
  }

  /// Snaps between token sets. There is only one, so no tweening is needed.
  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
