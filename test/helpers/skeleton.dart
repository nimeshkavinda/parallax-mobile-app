import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parallax_mobile_app/core/widgets/skeleton_block.dart';

/// Checks that visible placeholders have a distinct fill on the page.
void expectVisibleSkeleton(WidgetTester tester) {
  final blocks = find.byType(SkeletonBlock);
  expect(blocks, findsWidgets);
  final surface = Theme.of(tester.element(blocks.first)).colorScheme.surface;
  final boxes = find.descendant(
    of: blocks,
    matching: find.byType(DecoratedBox),
  );
  expect(boxes, findsWidgets);
  for (final box in tester.widgetList<DecoratedBox>(boxes)) {
    expect(
      box.decoration,
      isA<BoxDecoration>().having(
        (value) => value.color,
        'fill',
        allOf(isNotNull, isNot(surface)),
      ),
    );
  }
}
