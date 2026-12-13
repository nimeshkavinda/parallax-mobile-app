import 'package:material_ui/material_ui.dart';

/// Corner radii from DESIGN.md `rounded`.
abstract final class AppRadii {
  /// Buttons, inputs, rows and tag chips.
  static const BorderRadius sm = BorderRadius.all(Radius.circular(8));

  /// Cards, tiles and sheets.
  static const BorderRadius lg = BorderRadius.all(Radius.circular(16));
}
