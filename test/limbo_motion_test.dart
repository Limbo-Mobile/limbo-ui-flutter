import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

void main() {
  double opacityOf(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.descendant(
          of: find.byType(LimboReveal),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  testWidgets('a reveal waits for its delay and then shows the child',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LimboReveal(
          delay: Duration(milliseconds: 400),
          child: Text('hola'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(opacityOf(tester), 0);

    await tester.pumpAndSettle();
    expect(opacityOf(tester), 1);
  });

  testWidgets('a reveal shows at once with reduced motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LimboReveal(child: Text('hola')),
        ),
      ),
    );
    expect(opacityOf(tester), 1);
  });

  testWidgets('the state switcher ends up showing only the new state',
      (tester) async {
    Widget app(String state) => MaterialApp(
          home: LimboStateSwitcher(state: state, child: Text(state)),
        );
    await tester.pumpWidget(app('cargando'));
    await tester.pumpWidget(app('listo'));
    await tester.pumpAndSettle();

    expect(find.text('cargando'), findsNothing);
    expect(find.text('listo'), findsOneWidget);
  });
}
