import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

void main() {
  testWidgets('appends the requested skeleton placeholders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LimboItemsGrid(items: [], placeholderCount: 2),
        ),
      ),
    );

    expect(find.byType(LimboItemCardSkeleton), findsNWidgets(2));
  });
}
