import 'package:flutter/material.dart';

// Tema do app Rotas. Fonte dos valores: docs/design/guia-visual.md
// Escrito para Flutter 3.27+ (CardThemeData). Rode `flutter analyze`.

const _sans = 'Geist';
const _mono = 'GeistMono';

@immutable
class RotasColors extends ThemeExtension<RotasColors> {
  const RotasColors({
    required this.paper,
    required this.surface,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.line,
    required this.divider,
    required this.fieldBorder,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.accentTint,
    required this.onAccentTint,
    required this.warnTint,
    required this.onWarnTint,
    required this.okTint,
    required this.onOkTint,
    required this.danger,
    required this.driver,
    required this.warnMark,
  });

  final Color paper, surface, ink, ink2, muted, line, divider, fieldBorder;
  final Color accent, onAccent, accentText, accentTint, onAccentTint;
  final Color warnTint, onWarnTint, okTint, onOkTint, danger, driver;

  /// Selo numérico de alerta e anel da parada a conferir (guia: warn-mark).
  final Color warnMark;

  static const light = RotasColors(
    paper: Color(0xFFF5F2EC),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF16140F),
    ink2: Color(0xFF4A463E),
    muted: Color(0xFF6E685D),
    line: Color(0xFFE8E3D9),
    divider: Color(0xFFEFEBE3),
    fieldBorder: Color(0xFFDDD7CB),
    accent: Color(0xFFF04A0C),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFFB83607),
    accentTint: Color(0xFFFFE9DF),
    onAccentTint: Color(0xFF9A2E05),
    warnTint: Color(0xFFFFF1D6),
    onWarnTint: Color(0xFF6B4100),
    okTint: Color(0xFFE3F2E8),
    onOkTint: Color(0xFF17663C),
    danger: Color(0xFFB42318),
    driver: Color(0xFF1F5FD1),
    warnMark: Color(0xFFF2B544),
  );

  static const dark = RotasColors(
    paper: Color(0xFF171511),
    surface: Color(0xFF1F1D18),
    ink: Color(0xFFF3EFE7),
    ink2: Color(0xFFC9C2B5),
    muted: Color(0xFFA8A196),
    line: Color(0xFF36322B),
    divider: Color(0xFF2E2A24),
    fieldBorder: Color(0xFF36322B),
    accent: Color(0xFFFF5A1F),
    onAccent: Color(0xFF16140F),
    accentText: Color(0xFFFF8A5C),
    accentTint: Color(0xFF3A2116),
    onAccentTint: Color(0xFFFFB08F),
    warnTint: Color(0xFF33280F),
    onWarnTint: Color(0xFFF2C66D),
    okTint: Color(0xFF13301F),
    onOkTint: Color(0xFF7FD1A0),
    danger: Color(0xFFF97066),
    driver: Color(0xFF5B8DEF),
    warnMark: Color(0xFFF2C66D),
  );

  @override
  RotasColors copyWith() => this;

  @override
  RotasColors lerp(ThemeExtension<RotasColors>? other, double t) {
    if (other is! RotasColors) return this;
    return t < 0.5 ? this : other;
  }
}

/// Números: horário, km, contagem, número da parada.
class Mono {
  static const _tab = [FontFeature.tabularFigures()];

  static TextStyle xl(Color c) => TextStyle(
    fontFamily: _mono,
    fontSize: 92,
    fontWeight: FontWeight.w600,
    height: 0.85,
    letterSpacing: -5.5,
    color: c,
    fontFeatures: _tab,
  );

  static TextStyle l(Color c) => TextStyle(
    fontFamily: _mono,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.0,
    letterSpacing: -0.5,
    color: c,
    fontFeatures: _tab,
  );

  static TextStyle s(Color c) => TextStyle(
    fontFamily: _mono,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.0,
    color: c,
    fontFeatures: _tab,
  );

  static TextStyle overline(Color c) => TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.0,
    color: c,
  );
}

TextTheme _textTheme(RotasColors c) => TextTheme(
  displaySmall: TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: 1.05,
    letterSpacing: -1.2,
    color: c.ink,
  ),
  headlineSmall: TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w600,
    height: 1.1,
    letterSpacing: -0.8,
    color: c.ink,
  ),
  titleLarge: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.44,
    color: c.ink,
  ),
  titleMedium: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: c.ink,
  ),
  bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: c.ink),
  bodyMedium: TextStyle(fontSize: 15, height: 1.45, color: c.ink),
  bodySmall: TextStyle(fontSize: 13, height: 1.35, color: c.muted),
  labelLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
);

ThemeData buildRotasTheme(Brightness brightness) {
  final c = brightness == Brightness.light
      ? RotasColors.light
      : RotasColors.dark;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.ink,
    onSecondary: c.paper,
    error: c.danger,
    onError: c.surface,
    surface: c.surface,
    onSurface: c.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    fontFamily: _sans,
    textTheme: _textTheme(c),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        minimumSize: const Size.fromHeight(62),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: _sans,
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: c.fieldBorder, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: _sans,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ink2,
        minimumSize: const Size(44, 44),
        textStyle: const TextStyle(
          fontFamily: _sans,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: TextStyle(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.ink, width: 1.5),
      ),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.line),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      dragHandleColor: c.fieldBorder,
      dragHandleSize: const Size(40, 5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    extensions: [c],
  );
}
