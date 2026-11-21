import 'package:flutter/services.dart';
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

enum TemaAparencia {
  claro,
  escuro,
  altoContraste,
}

class AppTheme {
  static ThemeData tema(TemaAparencia tema) => switch (tema) {
        TemaAparencia.claro => claro,
        TemaAparencia.escuro => escuro,
        TemaAparencia.altoContraste => altoContraste,
      };

  static ThemeData temaPorIndice(int indice) =>
      tema(TemaAparencia.values[indice.clamp(0, TemaAparencia.values.length - 1)]);

  static final ThemeData claro = _construir(
    _EspecificacaoTema(
      brightness: Brightness.light,
      fundo: const Color(0xFFF3F5F8),
      cartao: const Color(0xFFFFFFFF),
      texto: const Color(0xFF16222E),
      secundario: const Color(0xFF4A5968),
      primaria: const Color(0xFF1B4B7A),
      onPrimaria: const Color(0xFFFFFFFF),
      ok: const Color(0xFF1B6B3A),
      bad: const Color(0xFFA32A2A),
      onBad: const Color(0xFFFFFFFF),
      warn: const Color(0xFF7A5000),
      linha: const Color(0xFFC9D1DB),
      balaoEntrada: const Color(0xFFE4E9F0),
      balaoSaida: const Color(0xFFD6E6F7),
      larguraBorda: 1,
    ),
  );

  static final ThemeData escuro = _construir(
    _EspecificacaoTema(
      brightness: Brightness.dark,
      fundo: const Color(0xFF0F1720),
      cartao: const Color(0xFF18232F),
      texto: const Color(0xFFEEF2F6),
      secundario: const Color(0xFFB2BECB),
      primaria: const Color(0xFF7FB2E5),
      onPrimaria: const Color(0xFF0F1720),
      ok: const Color(0xFF6CCB8C),
      bad: const Color(0xFFFF9A9A),
      onBad: const Color(0xFF0F1720),
      warn: const Color(0xFFF0C36A),
      linha: const Color(0xFF33414F),
      balaoEntrada: const Color(0xFF223040),
      balaoSaida: const Color(0xFF1E3A57),
      larguraBorda: 1,
    ),
  );

  static final ThemeData altoContraste = _construir(
    _EspecificacaoTema(
      brightness: Brightness.light,
      fundo: const Color(0xFFFFFFFF),
      cartao: const Color(0xFFFFFFFF),
      texto: const Color(0xFF000000),
      secundario: const Color(0xFF333333),
      primaria: const Color(0xFF003A70),
      onPrimaria: const Color(0xFFFFFFFF),
      ok: const Color(0xFF0B5A25),
      bad: const Color(0xFF8B0000),
      onBad: const Color(0xFFFFFFFF),
      warn: const Color(0xFF5C3A00),
      linha: const Color(0xFF000000),
      balaoEntrada: const Color(0xFFF0F0F0),
      balaoSaida: const Color(0xFFDCEBFA),
      larguraBorda: 2,
    ),
  );

  // Compatibilidade com referências existentes.
  static final ThemeData light = claro;

  static ThemeData _construir(_EspecificacaoTema e) {
    final overlay = e.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    final textTheme = TextTheme(
      displayLarge: TextStyle(fontSize: 36, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      displayMedium: TextStyle(fontSize: 32, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      displaySmall: TextStyle(fontSize: 28, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      headlineLarge: TextStyle(fontSize: 28, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      headlineMedium: TextStyle(fontSize: 26, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      headlineSmall: TextStyle(fontSize: 24, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      titleLarge: TextStyle(fontSize: 24, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      titleMedium: TextStyle(fontSize: 22, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      titleSmall: TextStyle(fontSize: 20, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      bodyLarge: TextStyle(fontSize: 20, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      bodyMedium: TextStyle(fontSize: 18, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      bodySmall: TextStyle(fontSize: 18, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      labelLarge: TextStyle(fontSize: 18, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      labelMedium: TextStyle(fontSize: 18, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
      labelSmall: TextStyle(fontSize: 18, color: e.texto, fontFamily: 'AtkinsonHyperlegible'),
    );
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 18)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'AtkinsonHyperlegible',
      brightness: e.brightness,
      colorScheme: ColorScheme(
        brightness: e.brightness,
        primary: e.primaria,
        onPrimary: e.onPrimaria,
        secondary: e.primaria,
        onSecondary: e.onPrimaria,
        error: e.bad,
        onError: e.onBad,
        surface: e.cartao,
        onSurface: e.texto,
      ),
      scaffoldBackgroundColor: e.fundo,
      extensions: [
        AppThemeColors(
          ok: e.ok,
          bad: e.bad,
          warn: e.warn,
          secundario: e.secundario,
          linha: e.linha,
          balaoEntrada: e.balaoEntrada,
          balaoSaida: e.balaoSaida,
        ),
      ],
      cardTheme: CardThemeData(
        color: e.cartao,
        surfaceTintColor: const Color(0x00000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: e.linha, width: e.larguraBorda),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: e.fundo,
        foregroundColor: e.texto,
        surfaceTintColor: const Color(0x00000000),
        systemOverlayStyle: overlay,
      ),
      inputDecorationTheme: InputDecorationTheme(
        constraints: const BoxConstraints(minHeight: 56),
        filled: true,
        fillColor: e.cartao,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _inputBorder(e.linha, e.larguraBorda),
        enabledBorder: _inputBorder(e.linha, e.larguraBorda),
        focusedBorder: _inputBorder(e.primaria, e.larguraBorda),
        disabledBorder: _inputBorder(e.linha, e.larguraBorda),
        errorBorder: _inputBorder(e.bad, e.larguraBorda),
        focusedErrorBorder: _inputBorder(e.bad, e.larguraBorda),
      ),
      textTheme: textTheme,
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
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle),
      textButtonTheme: TextButtonThemeData(style: buttonStyle),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
}

class _EspecificacaoTema {
  const _EspecificacaoTema({
    required this.brightness,
    required this.fundo,
    required this.cartao,
    required this.texto,
    required this.secundario,
    required this.primaria,
    required this.onPrimaria,
    required this.ok,
    required this.bad,
    required this.onBad,
    required this.warn,
    required this.linha,
    required this.balaoEntrada,
    required this.balaoSaida,
    required this.larguraBorda,
  });

  final Brightness brightness;
  final Color fundo;
  final Color cartao;
  final Color texto;
  final Color secundario;
  final Color primaria;
  final Color onPrimaria;
  final Color ok;
  final Color bad;
  final Color onBad;
  final Color warn;
  final Color linha;
  final Color balaoEntrada;
  final Color balaoSaida;
  final double larguraBorda;
}
