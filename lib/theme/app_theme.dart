// Astuto ABC - Aplicación educativa de lectoescritura
// Copyright (C) 2026 Jorge Maganto
//
// Este programa es software libre: puedes redistribuirlo y/o modificarlo
// bajo los términos de la Licencia Pública General de GNU publicada por
// la Free Software Foundation, ya sea la versión 3 de la Licencia, o
// (a tu elección) cualquier versión posterior.
//
// Este programa se distribuye con la esperanza de que sea útil,
// pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
// para más detalles (archivo LICENSE incluido con este programa).

import 'package:flutter/material.dart';

/// Paleta pastel suave + flat design infantil.
class AppColors {
  AppColors._();

  // Fondo crema
  static const Color cream = Color(0xFFFAF8F5);
  // Azul cielo suave
  static const Color skyBlue = Color(0xFFA8DADC);
  // Verde menta
  static const Color mint = Color(0xFFB7E4C7);
  // Coral suave
  static const Color coral = Color(0xFFFFADAD);
  // Amarillo pastel
  static const Color pastelYellow = Color(0xFFFDFFB6);

  // Apoyos
  static const Color ink = Color(0xFF4A4A4A);
  static const Color inkSoft = Color(0xFF7A7A7A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color paper = Color(0xFFFFFDF9);
  static const Color line = Color(0xFFE7E2DA);
  static const Color success = Color(0xFF8FD6A9);
  static const Color successInk = Color(0xFF2E7D52);

  // Colores rotativos para tarjetas infantiles.
  static const List<Color> pastels = <Color>[
    skyBlue,
    mint,
    coral,
    pastelYellow
  ];
}

const double kBorderRadius = 22.0;

/// Sombra muy sutil.
List<BoxShadow> subtleShadow(
    {double opacity = 0.08,
    double blur = 14,
    Offset offset = const Offset(0, 5)}) {
  return <BoxShadow>[
    BoxShadow(
      color: Colors.black.withValues(alpha: opacity),
      blurRadius: blur,
      offset: offset,
    ),
  ];
}

ThemeData buildAppTheme() {
  const ink = AppColors.ink;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: const ColorScheme.light(
      primary: AppColors.skyBlue,
      onPrimary: ink,
      secondary: AppColors.mint,
      onSecondary: ink,
      tertiary: AppColors.coral,
      surface: AppColors.paper,
      onSurface: ink,
      error: AppColors.coral,
      onError: ink,
    ),
    fontFamily: 'Nunito',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontFamily: 'Fredoka', fontWeight: FontWeight.w700, color: ink),
      headlineMedium: TextStyle(
          fontFamily: 'Fredoka', fontWeight: FontWeight.w700, color: ink),
      titleLarge: TextStyle(
          fontFamily: 'Fredoka', fontWeight: FontWeight.w700, color: ink),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: ink),
      bodyLarge: TextStyle(color: ink),
      bodyMedium: TextStyle(color: ink),
    ),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: ink),
    ),
    cardTheme: CardThemeData(
      color: AppColors.paper,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        side: const BorderSide(color: AppColors.line, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.skyBlue,
        foregroundColor: ink,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadius)),
        textStyle: const TextStyle(
            fontWeight: FontWeight.w700, fontSize: 18, fontFamily: 'Nunito'),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.line, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.skyBlue, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.paper,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius)),
      titleTextStyle: const TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: ink),
    ),
  );
}
