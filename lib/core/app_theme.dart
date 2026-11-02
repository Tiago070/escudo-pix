import 'package:flutter/material.dart';

class AppTheme {
  static const Color _azulEscuro = Color(0xFF163B65);
  static const Color _fundoClaro = Color(0xFFF7F7F5);
  static const Color _texto = Color(0xFF202124);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: _azulEscuro,
      onPrimary: Colors.white,
      surface: _fundoClaro,
      onSurface: _texto,
    ),
    scaffoldBackgroundColor: _fundoClaro,
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 36, color: _texto),
      displayMedium: TextStyle(fontSize: 32, color: _texto),
      displaySmall: TextStyle(fontSize: 28, color: _texto),
      headlineLarge: TextStyle(fontSize: 28, color: _texto),
      headlineMedium: TextStyle(fontSize: 26, color: _texto),
      headlineSmall: TextStyle(fontSize: 24, color: _texto),
      titleLarge: TextStyle(fontSize: 24, color: _texto),
      titleMedium: TextStyle(fontSize: 22, color: _texto),
      titleSmall: TextStyle(fontSize: 20, color: _texto),
      bodyLarge: TextStyle(fontSize: 20, color: _texto),
      bodyMedium: TextStyle(fontSize: 18, color: _texto),
      bodySmall: TextStyle(fontSize: 18, color: _texto),
      labelLarge: TextStyle(fontSize: 18, color: _texto),
      labelMedium: TextStyle(fontSize: 18, color: _texto),
      labelSmall: TextStyle(fontSize: 18, color: _texto),
    ),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
        (estados) => TextStyle(
          fontSize: 18,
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
