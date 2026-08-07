import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartspend/core/theme/app_theme.dart';
import 'package:smartspend/core/widgets/pin_boxes.dart';

Widget _wrap(int filled) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(
    body: Center(child: PinBoxes(length: 4, filledCount: filled)),
  ),
);

/// Steps the fill animation frame by frame.
///
/// `pumpAndSettle` is unusable here: the box awaiting the next digit holds a
/// cursor that blinks forever, so the tree never goes idle.
Future<void> _stepFrames(WidgetTester tester, {int frames = 20}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.takeException(), isNull);
  }
}

void main() {
  testWidgets('filling a box animates without an invalid opacity', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(0));
    await _stepFrames(tester, frames: 4);

    // The fill uses an overshooting curve, so mid-animation frames are where
    // an out-of-range Opacity would show up.
    await tester.pumpWidget(_wrap(1));
    await _stepFrames(tester);
  });

  testWidgets('every box can be filled in turn', (tester) async {
    await tester.pumpWidget(_wrap(0));
    for (var filled = 1; filled <= 4; filled++) {
      await tester.pumpWidget(_wrap(filled));
      await _stepFrames(tester);
    }
  });

  testWidgets('clearing a filled box animates back out cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(3));
    await _stepFrames(tester);

    await tester.pumpWidget(_wrap(0));
    await _stepFrames(tester);
  });
}
