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

/// Tipo de letra elegido para toda la partida.
///
/// Combina la fuente tipográfica con la capitalización que se aplica
/// tanto a las casillas del tablero como a las fichas de la bandeja.
enum LetterCase {
  /// minúsculas con letra imprenta (Nunito).
  lower,

  /// Letra escolar / ligada (Playwrite ES, España).
  school,

  /// MAYÚSCULAS con letra "palo" (Fredoka).
  upper,
}

extension LetterCaseX on LetterCase {
  /// Identificador estable para guardar en el histórico.
  String get id => name;

  /// Nombre natural mostrado a padres y niños (sin términos técnicos).
  String get label {
    switch (this) {
      case LetterCase.upper:
        return 'MAYÚSCULAS';
      case LetterCase.lower:
        return 'minúsculas';
      case LetterCase.school:
        return 'Letra Escolar';
    }
  }

  /// Aclaración amable para el botón.
  String get subtitle {
    switch (this) {
      case LetterCase.upper:
        return 'Letra grande y palo';
      case LetterCase.lower:
        return 'Letra de imprenta';
      case LetterCase.school:
        return 'Letra escolar ligada';
    }
  }

  /// Familia tipográfica empaquetada en assets/fonts.
  String get fontFamily {
    switch (this) {
      case LetterCase.upper:
        return 'Fredoka';
      case LetterCase.lower:
        return 'Nunito';
      case LetterCase.school:
        return 'PlaywriteES';
    }
  }

  /// Aplica la capitalización elegida al texto de sílabas y palabras.
  String apply(String text) {
    switch (this) {
      case LetterCase.upper:
        return text.toUpperCase();
      case LetterCase.lower:
        return text.toLowerCase();
      case LetterCase.school:
        // La letra escolar ligada se enseña en minúscula.
        return text.toLowerCase();
    }
  }

  /// Texto de muestra para el botón de selección.
  String get sample => apply('Ma');

  static LetterCase fromId(String? id) {
    return LetterCase.values.firstWhere(
      (e) => e.id == id,
      orElse: () => LetterCase.lower,
    );
  }
}
