import 'package:flutter/material.dart';

/// Three colours: PediAid blue for babies and children, ObgAid teal for
/// pregnancy and birth, magenta purple (#6C244C) for women’s health. Everything
/// else is navy and white, and red is kept for danger. Shades of these are the
/// only colours in the app.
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
    required this.mother,
    required this.woman,
    required this.plain,
    required this.danger,
    required this.dangerTint,
    required this.late,
    required this.lateTint,
  });

  final Color ground, surface, band, ink, soft, faint, line;
  final Color action, onAction, night, onNight;
  final Tone child, mother, woman, plain;
  final Color danger, dangerTint;

  /// Something whose day has passed: a quiet amber, never the red of danger.
  final Color late, lateTint;

  static const day = Palette(
    ground: Color(0xFFF7F9FC),
    surface: Color(0xFFFFFFFF),
    band: Color(0xFFEAEFF7),
    ink: Color(0xFF17254A),
    soft: Color(0xFF475577),
    faint: Color(0xFF5C6985),
    line: Color(0xFFE1E7F0),
    action: Color(0xFF17254A),
    onAction: Color(0xFFFFFFFF),
    night: Color(0xFF17254A),
    onNight: Color(0xFFFFFFFF),
    child: Tone(
      Color(0xFF1E88E5),
      Color(0xFF0F55A8),
      Color(0xFFE6F1FC),
      Color(0xFFD6E6FA),
      Color(0xFF1565C0),
    ),
    mother: Tone(
      Color(0xFF1A8078),
      Color(0xFF0D5C55),
      Color(0xFFE2EFEB),
      Color(0xFFD0E6E0),
      Color(0xFF0D5C55),
    ),
    woman: Tone(
      Color(0xFF9A4273),
      Color(0xFF6C244C),
      Color(0xFFF7EAF1),
      Color(0xFFF0DCE7),
      Color(0xFF6C244C),
    ),
    plain: Tone(
      Color(0xFF52648C),
      Color(0xFF475577),
      Color(0xFFE6EBF5),
      Color(0xFFDDE4F1),
      Color(0xFF17254A),
    ),
    danger: Color(0xFFC4261D),
    dangerTint: Color(0xFFFDEBE9),
    late: Color(0xFF7A4B00),
    lateTint: Color(0xFFFFEFD2),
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
    mother: Tone(
      Color(0xFF3AA298),
      Color(0xFF8AD6CC),
      Color(0xFF123A3B),
      Color(0xFF12504C),
      Color(0xFF0B4640),
    ),
    woman: Tone(
      Color(0xFFC777A2),
      Color(0xFFF0ABCD),
      Color(0xFF3E2036),
      Color(0xFF592A46),
      Color(0xFF5F2043),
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
    late: Color(0xFFF6CF8A),
    lateTint: Color(0xFF443419),
  );

  /// The same page pieces when they stand on the soft ground of [t]: spots and
  /// chosen things turn white, so they still show.
  Palette on(Tone t) => Palette(
    ground: t.tint,
    surface: surface,
    band: t.bold,
    ink: ink,
    soft: soft,
    faint: soft,
    line: Color.lerp(t.tint, ink, .16)!,
    action: action,
    onAction: onAction,
    night: night,
    onNight: onNight,
    child: _over(child),
    mother: _over(mother),
    woman: _over(woman),
    plain: _over(plain),
    danger: danger,
    dangerTint: dangerTint,
    late: late,
    lateTint: lateTint,
  );

  Tone _over(Tone own) =>
      Tone(own.mark, own.deep, surface, own.bold, own.solid);

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) =>
      t < .5 ? this : (other as Palette? ?? this);
}

/// A colour family: mark for shapes, deep for text, tint and bold for quiet
/// grounds under dark writing, solid for small strong marks.
class Tone {
  const Tone(this.mark, this.deep, this.tint, this.bold, this.solid);
  final Color mark, deep, tint, bold, solid;
}

/// One colour, one thing, on every screen. Named by meaning, so a page cannot
/// pick a colour because it looks nice there.
///
/// mother  pregnancy, birth and the mother      ObgAid teal
/// cycle   periods, infertility, women's health magenta purple
/// child   babies and children                  PediAid blue
/// care    doctors, bookings, tests, messages   navy
/// plain   everything else                      navy
/// alert   danger only                          red
enum ToneName { mother, cycle, child, care, alert, plain }

extension PaletteTones on Palette {
  Tone tone(ToneName n) => switch (n) {
    ToneName.mother => mother,
    ToneName.cycle => woman,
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

final _soft = <(Color, Brightness), ThemeData>{};

/// Everything inside stands on the soft ground of [tone].
class OnColour extends StatelessWidget {
  const OnColour(this.tone, {super.key, required this.child});
  final ToneName tone;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final p = b == Brightness.dark ? Palette.dusk : Palette.day;
    final t = p.tone(tone);
    return Wearing(
      tone,
      child: Theme(
        data: _soft[(t.tint, b)] ??= buildTheme(p.on(t), b),
        child: child,
      ),
    );
  }
}

/// The colour of the page or card around this: links, icons and drawings that
/// have none of their own wear it, so one page has one colour.
class Wearing extends InheritedWidget {
  const Wearing(this.tone, {super.key, required super.child});
  final ToneName tone;
  static ToneName of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Wearing>()?.tone ??
      ToneName.plain;

  /// [own], unless it is nobody's in particular.
  static ToneName or(BuildContext context, ToneName? own) =>
      own == null || own == ToneName.plain || own == ToneName.care
      ? of(context)
      : own;
  @override
  bool updateShouldNotify(Wearing old) => old.tone != tone;
}

/// Says that the desktop menu stands beside this page.
class InFrame extends InheritedWidget {
  const InFrame({super.key, required super.child});
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InFrame>() != null;
  @override
  bool updateShouldNotify(InFrame old) => false;
}

extension PaletteX on BuildContext {
  Palette get c => Theme.of(this).extension<Palette>()!;

  /// The page's own colours, even inside [OnColour].
  Palette get base =>
      Theme.of(this).brightness == Brightness.dark ? Palette.dusk : Palette.day;
  bool get isWide => MediaQuery.sizeOf(this).width >= 900;
}

const _fallback = ['AnekKannada', 'AnekDevanagari'];

/// Four sizes and two weights, and one large size for a single number. Anek is
/// drawn by Ek Type for Indian scripts, so Latin, Kannada and Devanagari sit
/// at the same visual size on one line.
///
/// title 24, head 17, body 16, small 14. Nothing to be read is smaller.
/// Numbers in running text are all one width, so ages, weights and times line
/// up under each other.
abstract final class T {
  /// For a word under an icon or beside a chart, never for a sentence.
  static const least = 12.0;
  static const _even = [FontFeature.tabularFigures()];
  static const _b = TextStyle(
    fontFamily: 'Anek',
    fontFamilyFallback: _fallback,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static final display = _b.copyWith(
    fontSize: 36,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -.8,
  );
  static final title = _b.copyWith(
    fontSize: 24,
    height: 1.12,
    fontWeight: FontWeight.w600,
    letterSpacing: -.3,
  );
  static final head = _b.copyWith(
    fontSize: 17,
    height: 1.22,
    fontWeight: FontWeight.w600,
    letterSpacing: -.1,
  );
  static final body = _b.copyWith(
    fontSize: 16,
    height: 1.38,
    fontWeight: FontWeight.w400,
    fontFeatures: _even,
  );
  static final strong = _b.copyWith(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    fontFeatures: _even,
  );
  static final small = _b.copyWith(
    fontSize: 14,
    height: 1.34,
    fontWeight: FontWeight.w400,
    fontFeatures: _even,
  );
  static final label = _b.copyWith(
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w600,
    fontFeatures: _even,
  );
}

/// How round a corner is. Everything square-ish uses one of these two, so a
/// card, a button, a field and a sheet all match. Circles (icons, faces,
/// switches, counts) stay circles.
abstract final class R {
  /// Small things inside a card: tags, thumbnails, bars.
  static const sm = 4.0;

  /// Cards, buttons, fields, sheets and the edge of the page.
  static const md = 8.0;
  static const all = BorderRadius.all(Radius.circular(md));
  static const shape = RoundedRectangleBorder(borderRadius: all);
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
    borderRadius: BorderRadius.circular(R.md),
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
    badgeTheme: BadgeThemeData(
      textStyle: T.label.copyWith(fontSize: T.least, height: 1),
    ),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.md)),
      width: 420,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(R.md)),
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
    dialogTheme: const DialogThemeData(shape: R.shape),
    popupMenuTheme: const PopupMenuThemeData(shape: R.shape),
    textButtonTheme: const TextButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(R.shape)),
    ),
    timePickerTheme: TimePickerThemeData(
      shape: R.shape,
      hourMinuteShape: R.shape,
      dayPeriodShape: R.shape,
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
      shape: R.shape,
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
