/// Remark field rules and their copy.
///
/// Pure functions, so the rules stay out of widgets and are unit tested on
/// their own.
library;

import 'package:flutter/widgets.dart' show StringCharacters;

/// The longest remark, in characters.
const int remarkMaxLength = 500;

/// Shown when the remark is empty or only spaces.
const String remarkRequiredMessage = 'Write a remark first.';

/// Shown when the remark is longer than [remarkMaxLength]. The field stops
/// at the limit, so this only guards other callers.
const String remarkTooLongMessage =
    'Keep the remark to $remarkMaxLength characters.';

/// Returns the error copy for [text], or null when it is a valid remark.
///
/// Leading and trailing spaces are ignored. Length counts characters as
/// the field's counter shows them, so an emoji counts once.
String? validateRemark(String text) {
  final value = text.trim();
  if (value.isEmpty) return remarkRequiredMessage;
  if (value.characters.length > remarkMaxLength) return remarkTooLongMessage;
  return null;
}
