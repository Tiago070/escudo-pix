import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:escudo_pix/core/app_theme.dart';

double _linearizar(double canal) {
  return canal <= 0.03928
      ? canal / 12.92
      : math.pow((canal + 0.055) / 1.055, 2.4).toDouble();
}

double _luminancia(Color cor) {
  final r = _linearizar(cor.r);
  final g = _linearizar(cor.g);
  final b = _linearizar(cor.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contraste(Color a, Color b) {
  final l1 = _luminancia(a);
  final l2 = _luminancia(b);
  final maisClaro = math.max(l1, l2);
  final maisEscuro = math.min(l1, l2);
  return (maisClaro + 0.05) / (maisEscuro + 0.05);
}

void main() {
  final temas = <String, (ThemeData, double)>{
    'claro': (AppTheme.claro, 4.5),
    'escuro': (AppTheme.escuro, 4.5),
    'alto contraste': (AppTheme.altoContraste, 7.0),
  };

  temas.forEach((nome, dados) {
    final theme = dados.$1;
    final minimo = dados.$2;
    final cores = theme.extension<AppThemeColors>()!;
    final texto = theme.textTheme.bodyMedium!.color!;
    final fundo = theme.scaffoldBackgroundColor;
    final cartao = theme.cardTheme.color ?? theme.colorScheme.surface;
    final primaria = theme.colorScheme.primary;
    final sobrePrimaria = theme.colorScheme.onPrimary;

    final pares = <String, (Color, Color)>{
      'texto e fundo': (texto, fundo),
      'texto e cartão': (texto, cartao),
      'secundário e fundo': (cores.secundario, fundo),
      'secundário e cartão': (cores.secundario, cartao),
      'secundário e balão de entrada': (cores.secundario, cores.balaoEntrada),
      'texto e balão de entrada': (texto, cores.balaoEntrada),
      'texto e balão de saída': (texto, cores.balaoSaida),
      'sobre-primária e primária': (sobrePrimaria, primaria),
      'primária e fundo': (primaria, fundo),
      'primária e cartão': (primaria, cartao),
      'ok sobre cartão': (cores.ok, cartao),
      'ok sobre fundo': (cores.ok, fundo),
      'bad sobre cartão': (cores.bad, cartao),
      'bad sobre fundo': (cores.bad, fundo),
      'warn sobre cartão': (cores.warn, cartao),
      'warn sobre fundo': (cores.warn, fundo),
    };

    group('contraste do tema $nome', () {
      pares.forEach((descricao, par) {
        test('$descricao tem contraste mínimo de $minimo', () {
          expect(_contraste(par.$1, par.$2), greaterThanOrEqualTo(minimo));
        });
      });
    });
  });
}
