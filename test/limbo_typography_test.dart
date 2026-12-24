import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

void main() {
  test('typography uses the configured font builder with each weight', () {
    LimboConfiguration().init(
      fontBuilder: (style) => style.copyWith(
        fontFamily: 'Built_${style.fontWeight?.value ?? 400}',
      ),
    );

    expect(LimboTypography.bodyMedium.fontFamily, 'Built_400');
    expect(LimboTypography.button.fontFamily, 'Built_700');
  });

  test('typography falls back to the font family name without a builder', () {
    LimboConfiguration().init(fontFamily: 'Poppins');

    expect(LimboTypography.bodyMedium.fontFamily, 'Poppins');
  });
}
