import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';
import 'package:limbo_ui_flutter/src/core/limbo_configuration.dart';

/// A centralised typography scale for `limbo_ui_flutter`.
///
/// Every style uses the font family configured via [LimboConfiguration].
/// Components must use these styles instead of calling [GoogleFonts] directly.
///
/// ```dart
/// // In main.dart (app side):
/// LimboConfiguration().init(fontFamily: 'Manrope');
///
/// // In any widget:
/// Text('Hola', style: LimboTypography.bodyMedium)
/// ```
class LimboTypography {
  LimboTypography._();

  // ── Heading ───────────────────────────────────────────────────────────────

  /// Large page/screen title. 22sp, bold.
  static TextStyle get headingLarge => LimboConfiguration().textStyle(TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: LimboColors.black,
      ));

  /// Section heading. 18sp, bold.
  static TextStyle get headingMedium => LimboConfiguration().textStyle(TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: LimboColors.black,
      ));

  /// Sub-section heading. 16sp, semibold.
  static TextStyle get headingSmall => LimboConfiguration().textStyle(TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: LimboColors.black,
      ));

  // ── Section title (with dividers) ─────────────────────────────────────────

  /// Used in [LimboOptionsTitle]. 24sp, medium weight, primary color.
  static TextStyle get sectionTitle => LimboConfiguration().textStyle(TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: LimboColors.primary,
      ));

  /// Used in [LimboCategoryTitle]. 18sp, normal weight.
  static TextStyle get categoryTitle => LimboConfiguration().textStyle(TextStyle(
        fontSize: 18,
        letterSpacing: 0.4,
        color: LimboColors.black,
      ));

  // ── Body ──────────────────────────────────────────────────────────────────

  /// Standard body text. 16sp.
  static TextStyle get bodyLarge => LimboConfiguration().textStyle(TextStyle(
        fontSize: 16,
        color: LimboColors.black,
      ));

  /// Secondary body text. 14sp.
  static TextStyle get bodyMedium => LimboConfiguration().textStyle(TextStyle(
        fontSize: 14,
        color: LimboColors.black,
      ));

  /// Small body text. 13sp.
  static TextStyle get bodySmall => LimboConfiguration().textStyle(TextStyle(
        fontSize: 13,
        color: LimboColors.darkerText,
      ));

  // ── Label / Filter ────────────────────────────────────────────────────────

  /// Filter/slider price labels. 14sp.
  static TextStyle get filterLabel => LimboConfiguration().textStyle(TextStyle(
        fontSize: 14,
        color: LimboColors.black,
      ));

  /// Filter section heading (e.g. "Escala de Precios"). 17sp.
  static TextStyle get filterSectionHeading => LimboConfiguration().textStyle(TextStyle(
        fontSize: 17,
        color: LimboColors.black,
      ));

  /// Color grid label. 11sp.
  static TextStyle get colorLabel => LimboConfiguration().textStyle(TextStyle(
        fontSize: 11,
        color: LimboColors.black,
      ));

  // ── Button ────────────────────────────────────────────────────────────────

  /// Text inside [LimboButton]. 16sp, bold, white.
  static TextStyle get button => LimboConfiguration().textStyle(const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ));

  /// Auth button text. 15sp, bold, white.
  static TextStyle get authButton => LimboConfiguration().textStyle(const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ));

  // ── Form ──────────────────────────────────────────────────────────────────

  /// Input hint text. 14sp, gray.
  static TextStyle get hint => LimboConfiguration().textStyle(TextStyle(
        fontSize: 14,
        color: LimboColors.gray,
      ));

  // ── Sort options ──────────────────────────────────────────────────────────

  /// Sort-option label. 15sp.
  static TextStyle get sortLabel => LimboConfiguration().textStyle(TextStyle(
        fontSize: 15,
        color: LimboColors.black,
      ));

  /// Sort-option label when selected. 15sp, bold.
  static TextStyle get sortLabelSelected => LimboConfiguration().textStyle(TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: LimboColors.black,
      ));
}
