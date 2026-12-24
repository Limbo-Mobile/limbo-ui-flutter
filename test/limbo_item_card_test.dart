import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

Future<void> _pump(WidgetTester tester, LimboItemData item) =>
    tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 170,
            height: LimboItemsGrid.defaultItemHeight,
            child: LimboItemCard(item: item),
          ),
        ),
      ),
    );

LimboItemData _item({
  double discount = 0,
  int colors = 0,
  bool tags = false,
}) =>
    LimboItemData(
      storeName: 'Stylo Bunker',
      productName: 'Cardigan Lino Manga Larga Americano Moda Hombre',
      image: const AssetImage('missing.png'),
      price: 200,
      discount: discount,
      freeShipping: tags,
      isNew: tags,
      colors: [
        for (var i = 0; i < colors; i++) {'color': Colors.red, 'label': '$i'},
      ],
    );

void main() {
  testWidgets('shows the final price, the discount and the tags',
      (tester) async {
    await _pump(tester, _item(discount: 0.38, tags: true));

    expect(find.text('S/ 124.00', findRichText: true), findsOneWidget);
    expect(find.text('S/ 200.00'), findsOneWidget);
    expect(find.text('38% OFF'), findsOneWidget);
    expect(find.text('Envío gratis'), findsOneWidget);
    expect(find.text('Nuevo'), findsOneWidget);
  });

  testWidgets('hides the discount and the tags that do not apply',
      (tester) async {
    await _pump(tester, _item());

    expect(find.textContaining('OFF'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Antes')), findsNothing);
    expect(find.text('Envío gratis'), findsNothing);
    expect(find.text('Nuevo'), findsNothing);
  });

  testWidgets('counts the colours only when they do not all fit',
      (tester) async {
    await _pump(tester, _item(colors: 3));
    expect(find.text('3'), findsNothing);

    await _pump(tester, _item(colors: 5));
    expect(find.text('5'), findsOneWidget);
  });
}
