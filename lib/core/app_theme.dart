import 'package:material_ui/material_ui.dart';

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.ok,
    required this.bad,
    required this.warn,
    required this.secundario,
    required this.linha,
    required this.balaoEntrada,
    required this.balaoSaida,
  });

  final Color ok;
  final Color bad;
  final Color warn;
  final Color secundario;
  final Color linha;
  final Color balaoEntrada;
  final Color balaoSaida;

  @override
  AppThemeColors copyWith({
    Color? ok,
    Color? bad,
    Color? warn,
    Color? secundario,
    Color? linha,
    Color? balaoEntrada,
    Color? balaoSaida,
  }) {
    return AppThemeColors(
      ok: ok ?? this.ok,
      bad: bad ?? this.bad,
      warn: warn ?? this.warn,
      secundario: secundario ?? this.secundario,
      linha: linha ?? this.linha,
      balaoEntrada: balaoEntrada ?? this.balaoEntrada,
      balaoSaida: balaoSaida ?? this.balaoSaida,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) {
      return this;
    }

    return AppThemeColors(
      ok: Color.lerp(ok, other.ok, t)!,
      bad: Color.lerp(bad, other.bad, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      secundario: Color.lerp(secundario, other.secundario, t)!,
      linha: Color.lerp(linha, other.linha, t)!,
      balaoEntrada: Color.lerp(balaoEntrada, other.balaoEntrada, t)!,
      balaoSaida: Color.lerp(balaoSaida, other.balaoSaida, t)!,
    );
  }
}

class AppTheme {
  static const Color _fundo = Color(0xFFF3F5F8);
  static const Color _cartao = Color(0xFFFFFFFF);
  static const Color _texto = Color(0xFF16222E);
  static const Color _secundario = Color(0xFF4A5968);
  static const Color _primaria = Color(0xFF1B4B7A);
  static const Color _ok = Color(0xFF1B6B3A);
  static const Color _bad = Color(0xFFA32A2A);
  static const Color _warn = Color(0xFF7A5000);
  static const Color _linha = Color(0xFFC9D1DB);
  static const Color _balaoEntrada = Color(0xFFE4E9F0);
  static const Color _balaoSaida = Color(0xFFD6E6F7);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: 'AtkinsonHyperlegible',
    colorScheme: const ColorScheme.light(
      primary: _primaria,
      onPrimary: Colors.white,
      surface: _cartao,
      onSurface: _texto,
      error: _bad,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: _fundo,
    extensions: const [
      AppThemeColors(
        ok: _ok,
        bad: _bad,
        warn: _warn,
        secundario: _secundario,
        linha: _linha,
        balaoEntrada: _balaoEntrada,
        balaoSaida: _balaoSaida,
      ),
    ],
    cardTheme: CardThemeData(
      color: _cartao,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _linha, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      constraints: const BoxConstraints(minHeight: 56),
      filled: true,
      fillColor: _cartao,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _inputBorder(_linha),
      enabledBorder: _inputBorder(_linha),
      focusedBorder: _inputBorder(_primaria),
      disabledBorder: _inputBorder(_linha),
      errorBorder: _inputBorder(_bad),
      focusedErrorBorder: _inputBorder(_bad),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 36,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      displayMedium: TextStyle(
        fontSize: 32,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      displaySmall: TextStyle(
        fontSize: 28,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      titleLarge: TextStyle(
        fontSize: 24,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      titleMedium: TextStyle(
        fontSize: 22,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      titleSmall: TextStyle(
        fontSize: 20,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      bodyLarge: TextStyle(
        fontSize: 20,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      bodyMedium: TextStyle(
        fontSize: 18,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      bodySmall: TextStyle(
        fontSize: 18,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      labelLarge: TextStyle(
        fontSize: 18,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      labelMedium: TextStyle(
        fontSize: 18,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
      labelSmall: TextStyle(
        fontSize: 18,
        color: _texto,
        fontFamily: 'AtkinsonHyperlegible',
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
        (estados) => TextStyle(
          fontSize: 18,
          fontFamily: 'AtkinsonHyperlegible',
          fontWeight: estados.contains(WidgetState.selected)
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
    ),
    elevatedButtonTheme: _buttonTheme,
    filledButtonTheme: _filledButtonTheme,
    outlinedButtonTheme: _outlinedButtonTheme,
    textButtonTheme: _textButtonTheme,
  );

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: 2),
  );

  static final ButtonStyle _buttonStyle = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 56)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    ),
    textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 18)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static final ElevatedButtonThemeData _buttonTheme = ElevatedButtonThemeData(
    style: _buttonStyle,
  );

  static final FilledButtonThemeData _filledButtonTheme =
      FilledButtonThemeData(style: _buttonStyle);

  static final OutlinedButtonThemeData _outlinedButtonTheme =
      OutlinedButtonThemeData(style: _buttonStyle);

  static final TextButtonThemeData _textButtonTheme =
      TextButtonThemeData(style: _buttonStyle);
}
