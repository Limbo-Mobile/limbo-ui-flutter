import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

void main() {
  testWidgets('shows the initial without a photo and reports taps',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: LimboCategoryTile(label: 'Camisas', onTap: () => taps++),
        ),
      ),
    );

    expect(find.text('C'), findsOneWidget);
    await tester.tap(find.text('Camisas'));
    expect(taps, 1);
  });

  testWidgets('the segmented control reports the tapped option',
      (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: LimboSegmentedControl<String>(
            options: const ['Hombre', 'Mujer'],
            selected: 'Hombre',
            labelOf: (o) => o,
            onSelected: (o) => picked = o,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mujer'));
    expect(picked, 'Mujer');
  });
}
