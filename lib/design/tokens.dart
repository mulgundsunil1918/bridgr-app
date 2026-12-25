import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Two colours, taken from the sister apps: PediAid blue for babies and
/// children, ObgAid teal for women. Everything else is navy and white, and red
/// is kept for danger. Shades of these are the only colours in the app.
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
    required this.child,
    required this.woman,
    required this.plain,
    required this.danger,
    required this.dangerTint,
  });

  final Color ground, surface, band, ink, soft, faint, line;
  final Color action, onAction, night, onNight;
  final Tone child, woman, plain;
  final Color danger, dangerTint;

  static const day = Palette(
    ground: Color(0xFFF3F6FB),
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
    child: Tone(
      Color(0xFF1E88E5),
      Color(0xFF0F55A8),
      Color(0xFFE3EFFF),
      Color(0xFFC7DEFB),
      Color(0xFF1565C0),
    ),
    woman: Tone(
      Color(0xFF1A8078),
      Color(0xFF0D5C55),
      Color(0xFFDFF1EE),
      Color(0xFFBADFD9),
      Color(0xFF0D5C55),
    ),
    plain: Tone(
      Color(0xFF52648C),
      Color(0xFF475577),
      Color(0xFFE6EBF5),
      Color(0xFFDDE4F1),
      Color(0xFF17254A),
    ),
    danger: Color(0xFFC4261D),
    dangerTint: Color(0xFFFFE3DF),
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
    child: Tone(
      Color(0xFF5B9BD5),
      Color(0xFF90C0FF),
      Color(0xFF16335A),
      Color(0xFF17457F),
      Color(0xFF0F4585),
    ),
    woman: Tone(
      Color(0xFF3AA298),
      Color(0xFF8AD6CC),
      Color(0xFF123A3B),
      Color(0xFF12504C),
      Color(0xFF0B4640),
    ),
    plain: Tone(
      Color(0xFF93A5B8),
      Color(0xFFB4C3D2),
      Color(0xFF223250),
      Color(0xFF26395A),
      Color(0xFF1C2E4D),
    ),
    danger: Color(0xFFFF9A8F),
    dangerTint: Color(0xFF4A2226),
  );

  /// The same page pieces when they stand on a full-strength colour: writing
  /// turns white, and white pills turn to frosted ones.
  Palette on(Tone t) => Palette(
    ground: t.solid,
    surface: const Color(0x1FFFFFFF),
    band: const Color(0x26FFFFFF),
    ink: const Color(0xFFFFFFFF),
    soft: const Color(0xF2FFFFFF),
    faint: const Color(0xEBFFFFFF),
    line: const Color(0x40FFFFFF),
    action: const Color(0xFFFFFFFF),
    onAction: t.solid,
    night: night,
    onNight: onNight,
    child: _frost(child, t),
    woman: _frost(woman, t),
    plain: _frost(plain, t),
    danger: const Color(0xFFFFFFFF),
    dangerTint: const Color(0x33FFFFFF),
  );

  static Tone _frost(Tone own, Tone under) => Tone(
    const Color(0xFFFFFFFF),
    const Color(0xFFFFFFFF),
    const Color(0x26FFFFFF),
    const Color(0x26FFFFFF),
    under.solid,
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) =>
      t < .5 ? this : (other as Palette? ?? this);
}

/// A colour family: mark for shapes, deep for text, tint and bold for quiet
/// grounds under dark writing, solid for the grounds that carry white.
class Tone {
  const Tone(this.mark, this.deep, this.tint, this.bold, this.solid);
  final Color mark, deep, tint, bold, solid;
}

/// One colour, one thing, on every screen. Named by meaning, so a page cannot
/// pick a colour because it looks nice there.
///
/// mother  pregnancy, birth and the mother      ObgAid teal
/// cycle   periods and women's health           ObgAid teal
/// child   babies and children                  PediAid blue
/// care    doctors, bookings, tests, messages   navy
/// plain   everything else                      navy
/// alert   danger only                          red
enum ToneName { mother, cycle, child, care, alert, plain }

extension PaletteTones on Palette {
  Tone tone(ToneName n) => switch (n) {
    ToneName.mother || ToneName.cycle => woman,
    ToneName.child => child,
    ToneName.care || ToneName.plain => plain,
    ToneName.alert => Tone(
      danger,
      danger,
      dangerTint,
      dangerTint,
      const Color(0xFFB3261E),
    ),
  };
}

final _solid = <(Color, Brightness), ThemeData>{};

/// Everything inside is written on the full-strength colour of [tone].
class OnColour extends StatelessWidget {
  const OnColour(this.tone, {super.key, required this.child});
  final ToneName tone;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final p = b == Brightness.dark ? Palette.dusk : Palette.day;
    final t = p.tone(tone);
    return Theme(
      data: _solid[(t.solid, b)] ??= buildTheme(p.on(t), b),
      child: child,
    );
  }
}

extension PaletteX on BuildContext {
  Palette get c => Theme.of(this).extension<Palette>()!;

  /// The page's own colours, even inside [OnColour].
  Palette get base =>
      Theme.of(this).brightness == Brightness.dark ? Palette.dusk : Palette.day;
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
  final scheme = ColorScheme.fromSeed(seedColor: p.child.solid, brightness: b)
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
      selectionColor: p.child.mark.withValues(alpha: .25),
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
      backgroundColor: b == Brightness.light ? Palette.day.ink : p.band,
      contentTextStyle: T.small.copyWith(color: Colors.white),
      actionTextColor: const Color(0xFF9CC8FF),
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
        (s) => s.contains(WidgetState.selected) ? p.plain.bold : p.ground,
      ),
      hourMinuteTextColor: p.ink,
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.plain.bold : p.surface,
      ),
      dayPeriodTextColor: p.ink,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: p.plain.tint,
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

/// Wraps a coloured header that runs behind the phone's clock and battery, so
/// the phone draws those in white while the header is under them.
class WhiteClock extends StatelessWidget {
  const WhiteClock({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
    ),
    child: child,
  );
}
