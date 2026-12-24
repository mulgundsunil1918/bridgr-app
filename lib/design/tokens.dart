import 'package:flutter/material.dart';

/// Colour comes from the Bridgr deck: navy, teal, coral, amber and their tints.
/// `deep` variants exist because the deck's teal, coral and amber are too light
/// to carry text on white.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.ground,
    required this.surface,
    required this.band,
    required this.ink,
    required this.soft,
    required this.faint,
    required this.line,
    required this.action,
    required this.onAction,
    required this.night,
    required this.onNight,
    required this.teal,
    required this.tealDeep,
    required this.tealTint,
    required this.coral,
    required this.coralDeep,
    required this.coralTint,
    required this.amber,
    required this.amberDeep,
    required this.amberTint,
    required this.blue,
    required this.blueDeep,
    required this.blueTint,
    required this.danger,
    required this.dangerTint,
    required this.tealBold,
    required this.coralBold,
    required this.amberBold,
    required this.blueBold,
    required this.plainBold,
  });

  final Color ground, surface, band, ink, soft, faint, line;
  final Color action, onAction, night, onNight;
  final Color teal, tealDeep, tealTint;
  final Color coral, coralDeep, coralTint;
  final Color amber, amberDeep, amberTint;
  final Color blue, blueDeep, blueTint;
  final Color danger, dangerTint;

  /// Full-strength grounds. `ink` is readable on every one of them.
  final Color tealBold, coralBold, amberBold, blueBold, plainBold;

  static const day = Palette(
    ground: Color(0xFFF1F4FB),
    surface: Color(0xFFFFFFFF),
    band: Color(0xFFE6EBF5),
    ink: Color(0xFF17254A),
    soft: Color(0xFF475577),
    faint: Color(0xFF5C6985),
    line: Color(0xFFDCE2EE),
    action: Color(0xFF17254A),
    onAction: Color(0xFFFFFFFF),
    night: Color(0xFF17254A),
    onNight: Color(0xFFFFFFFF),
    teal: Color(0xFF1E9C8B),
    tealDeep: Color(0xFF00635C),
    tealTint: Color(0xFFD5F4EC),
    coral: Color(0xFFE76A52),
    coralDeep: Color(0xFF9C3322),
    coralTint: Color(0xFFFFE6DF),
    amber: Color(0xFFF0AE2E),
    amberDeep: Color(0xFF6F4A00),
    amberTint: Color(0xFFFFF1CF),
    blue: Color(0xFF4A86D8),
    blueDeep: Color(0xFF1C4C8C),
    blueTint: Color(0xFFE0EDFF),
    danger: Color(0xFFC4261D),
    dangerTint: Color(0xFFFFE3DF),
    tealBold: Color(0xFF6ADBC6),
    coralBold: Color(0xFFFFA48D),
    amberBold: Color(0xFFFFCF66),
    blueBold: Color(0xFF9BC7FF),
    plainBold: Color(0xFFDDE4F1),
  );

  /// Night theme. Built for the 3 am feed, so it is low-glare navy, not black.
  static const dusk = Palette(
    ground: Color(0xFF0E1B2E),
    surface: Color(0xFF15263D),
    band: Color(0xFF223250),
    ink: Color(0xFFEAF1F6),
    soft: Color(0xFFB4C3D2),
    faint: Color(0xFF93A5B8),
    line: Color(0xFF2A3D56),
    action: Color(0xFFD5E2F2),
    onAction: Color(0xFF0E1B2E),
    night: Color(0xFF0A1423),
    onNight: Color(0xFFEAF1F6),
    teal: Color(0xFF2FB5A9),
    tealDeep: Color(0xFF8FE0D6),
    tealTint: Color(0xFF123C41),
    coral: Color(0xFFE6816F),
    coralDeep: Color(0xFFF5B3A7),
    coralTint: Color(0xFF452A2D),
    amber: Color(0xFFE6B65A),
    amberDeep: Color(0xFFF1D190),
    amberTint: Color(0xFF3E3524),
    blue: Color(0xFF6FA3D1),
    blueDeep: Color(0xFFABD0EF),
    blueTint: Color(0xFF1C3957),
    danger: Color(0xFFFF9A8F),
    dangerTint: Color(0xFF4A2226),
    tealBold: Color(0xFF17635F),
    coralBold: Color(0xFF85402F),
    amberBold: Color(0xFF6B5016),
    blueBold: Color(0xFF274F82),
    plainBold: Color(0xFF26395A),
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) =>
      t < .5 ? this : (other as Palette? ?? this);
}

/// A colour family: mark for shapes, deep for text, tint for quiet grounds,
/// bold for the ones that carry a page.
class Tone {
  const Tone(this.mark, this.deep, this.tint, this.bold);
  final Color mark, deep, tint, bold;
}

/// One colour, one thing, on every screen. Named by meaning, so a page cannot
/// pick a colour because it looks nice there.
///
/// mother  pregnancy, birth and the mother      coral
/// cycle   periods and women's health           yellow
/// child   babies and children                  green
/// care    doctors, bookings, tests, messages   blue
/// alert   danger only                          red
/// plain   everything else                      white and navy
enum ToneName { mother, cycle, child, care, alert, plain }

extension PaletteTones on Palette {
  Tone tone(ToneName n) => switch (n) {
    ToneName.mother => Tone(coral, coralDeep, coralTint, coralBold),
    ToneName.cycle => Tone(amber, amberDeep, amberTint, amberBold),
    ToneName.child => Tone(teal, tealDeep, tealTint, tealBold),
    ToneName.care => Tone(blue, blueDeep, blueTint, blueBold),
    ToneName.alert => Tone(danger, danger, dangerTint, dangerTint),
    ToneName.plain => Tone(faint, soft, band, plainBold),
  };
}

extension PaletteX on BuildContext {
  Palette get c => Theme.of(this).extension<Palette>()!;
  bool get isWide => MediaQuery.sizeOf(this).width >= 900;
}

const _fallback = ['AnekKannada', 'AnekDevanagari'];

/// Six sizes, no more. Anek is drawn by Ek Type for Indian scripts, so Latin,
/// Kannada and Devanagari sit at the same visual size on one line.
abstract final class T {
  static const _b = TextStyle(
    fontFamily: 'Anek',
    fontFamilyFallback: _fallback,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static final display = _b.copyWith(
    fontSize: 36,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -.9,
  );
  static final title = _b.copyWith(
    fontSize: 25,
    height: 1.08,
    fontWeight: FontWeight.w700,
    letterSpacing: -.4,
  );
  static final head = _b.copyWith(
    fontSize: 17.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -.2,
  );
  static final body = _b.copyWith(
    fontSize: 15.5,
    height: 1.38,
    fontWeight: FontWeight.w400,
  );
  static final strong = _b.copyWith(
    fontSize: 15.5,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );
  static final small = _b.copyWith(
    fontSize: 13.5,
    height: 1.33,
    fontWeight: FontWeight.w400,
  );
  static final label = _b.copyWith(
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w600,
  );
}

ThemeData buildTheme(Palette p, Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: p.blue, brightness: b)
      .copyWith(
        primary: p.action,
        onPrimary: p.onAction,
        surface: p.surface,
        onSurface: p.ink,
        error: p.danger,
        outline: p.line,
        surfaceTint: Colors.transparent,
      );
  OutlineInputBorder border(Color c, [double w = 1.4]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: c, width: w),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.ground,
    fontFamily: 'Anek',
    fontFamilyFallback: _fallback,
    extensions: [p],
    splashFactory: InkSparkle.splashFactory,
    dividerColor: p.line,
    textTheme: TextTheme(
      bodyLarge: T.body.copyWith(color: p.ink),
      bodyMedium: T.body.copyWith(color: p.ink),
      bodySmall: T.small.copyWith(color: p.soft),
      titleLarge: T.head.copyWith(color: p.ink),
      titleMedium: T.strong.copyWith(color: p.ink),
      labelLarge: T.strong.copyWith(color: p.ink),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.action,
      selectionColor: p.blue.withValues(alpha: .25),
      selectionHandleColor: p.action,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: T.body.copyWith(color: p.faint),
      errorStyle: T.small.copyWith(color: p.danger),
      errorMaxLines: 3,
      enabledBorder: border(p.line),
      focusedBorder: border(p.action, 2),
      errorBorder: border(p.danger),
      focusedErrorBorder: border(p.danger, 2),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: b == Brightness.light ? p.ink : p.tealTint,
      contentTextStyle: T.small.copyWith(color: Colors.white),
      actionTextColor: const Color(0xFF8FE0D6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      width: 420,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onAction : p.faint,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.action : p.band,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.action : p.faint,
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: p.surface,
      dialBackgroundColor: p.ground,
      hourMinuteColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.plainBold : p.ground,
      ),
      hourMinuteTextColor: p.ink,
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.plainBold : p.surface,
      ),
      dayPeriodTextColor: p.ink,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: p.tealTint,
      headerForegroundColor: p.ink,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}
