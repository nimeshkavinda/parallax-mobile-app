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
    required this.surfaceTint,
    required this.status1,
    required this.status2,
    required this.status3,
    required this.status4,
    required this.status5,
    required this.status6,
    required this.status7,
    required this.status8,
    required this.status9,
    required this.chipConfirmedBg,
    required this.chipConfirmedInk,
    required this.chipCancelledBg,
    required this.chipCancelledInk,
    required this.chipDeliveredBg,
    required this.chipDeliveredInk,
    required this.chipNeutralBg,
    required this.chipNeutralInk,
    required this.accent,
    required this.scrim,
    required this.tagBg,
    required this.tagInk,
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
    surfaceTint: Color(0xFFECF7FE),
    status1: Color(0xFF8077EE),
    status2: Color(0xFFF3A34F),
    status3: Color(0xFF58C373),
    status4: Color(0xFF8FEFE3),
    status5: Color(0xFF4297CE),
    status6: Color(0xFFDC772C),
    status7: Color(0xFF53CC49),
    status8: Color(0xFFE7EA54),
    status9: Color(0xFFEB73F8),
    chipConfirmedBg: Color(0xFFD5EEF8),
    chipConfirmedInk: Color(0xFF1E73BE),
    chipCancelledBg: Color(0xFFFAD6CB),
    chipCancelledInk: Color(0xFF822E22),
    chipDeliveredBg: Color(0xFFE2FCE4),
    chipDeliveredInk: Color(0xFF19813C),
    chipNeutralBg: Color(0xFFF8FAFF),
    chipNeutralInk: Color(0xFF606060),
    accent: Color(0xFF42BFEC),
    scrim: Color(0xFFCDD4D9),
    tagBg: Color(0xFFFEEAEA),
    tagInk: Color(0xFFB42323),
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

  /// Pale blue behind the inner tiles of an open status accordion, and
  /// the empty part of the ratio ring.
  final Color surfaceTint;

  /// Status legend color 1, purple.
  final Color status1;

  /// Status legend color 2, orange.
  final Color status2;

  /// Status legend color 3, green.
  final Color status3;

  /// Status legend color 4, light teal.
  final Color status4;

  /// Status legend color 5, blue.
  final Color status5;

  /// Status legend color 6, dark orange.
  final Color status6;

  /// Status legend color 7, bright green. Unknown statuses use it.
  final Color status7;

  /// Status legend color 8, yellow.
  final Color status8;

  /// Status legend color 9, pink.
  final Color status9;

  /// Confirmed chip background.
  final Color chipConfirmedBg;

  /// Confirmed chip text, the brand blue.
  final Color chipConfirmedInk;

  /// Cancelled chip background.
  final Color chipCancelledBg;

  /// Cancelled chip text.
  final Color chipCancelledInk;

  /// Delivered chip background.
  final Color chipDeliveredBg;

  /// Delivered chip text.
  final Color chipDeliveredInk;

  /// Neutral chip background, for statuses without a drawn chip.
  final Color chipNeutralBg;

  /// Neutral chip text.
  final Color chipNeutralInk;

  /// Accent cyan for tab indicators and timeline dots and lines.
  final Color accent;

  /// Grey behind the order detail sheet.
  final Color scrim;

  /// Tag chip background, for example "No Specified Tags".
  final Color tagBg;

  /// Tag chip text.
  final Color tagInk;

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
    Color? surfaceTint,
    Color? status1,
    Color? status2,
    Color? status3,
    Color? status4,
    Color? status5,
    Color? status6,
    Color? status7,
    Color? status8,
    Color? status9,
    Color? chipConfirmedBg,
    Color? chipConfirmedInk,
    Color? chipCancelledBg,
    Color? chipCancelledInk,
    Color? chipDeliveredBg,
    Color? chipDeliveredInk,
    Color? chipNeutralBg,
    Color? chipNeutralInk,
    Color? accent,
    Color? scrim,
    Color? tagBg,
    Color? tagInk,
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
      surfaceTint: surfaceTint ?? this.surfaceTint,
      status1: status1 ?? this.status1,
      status2: status2 ?? this.status2,
      status3: status3 ?? this.status3,
      status4: status4 ?? this.status4,
      status5: status5 ?? this.status5,
      status6: status6 ?? this.status6,
      status7: status7 ?? this.status7,
      status8: status8 ?? this.status8,
      status9: status9 ?? this.status9,
      chipConfirmedBg: chipConfirmedBg ?? this.chipConfirmedBg,
      chipConfirmedInk: chipConfirmedInk ?? this.chipConfirmedInk,
      chipCancelledBg: chipCancelledBg ?? this.chipCancelledBg,
      chipCancelledInk: chipCancelledInk ?? this.chipCancelledInk,
      chipDeliveredBg: chipDeliveredBg ?? this.chipDeliveredBg,
      chipDeliveredInk: chipDeliveredInk ?? this.chipDeliveredInk,
      chipNeutralBg: chipNeutralBg ?? this.chipNeutralBg,
      chipNeutralInk: chipNeutralInk ?? this.chipNeutralInk,
      accent: accent ?? this.accent,
      scrim: scrim ?? this.scrim,
      tagBg: tagBg ?? this.tagBg,
      tagInk: tagInk ?? this.tagInk,
    );
  }

  /// Snaps between token sets. There is only one, so no tweening is needed.
  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
