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

/// Nivel de dificultad de una partida.
///
/// Cada nivel presenta **más tarjetas por pantalla**: el tablero se divide
/// en FILAS x COLUMNAS y el número de fichas sobre las que elegir siempre
/// es igual al número de columnas del tablero.
///
/// Orden (de menor a mayor dificultad): Piedra, Bronce, Plata, Oro.
enum Difficulty {
  /// Piedra (1x4).
  piedra,

  /// Bronce (2x4).
  bronce,

  /// Plata (2x5).
  plata,

  /// Oro (4x5).
  oro,
}

extension DifficultyX on Difficulty {
  /// Identificador estable para guardar en base de datos e histórico.
  String get id => name;

  /// Nombre natural mostrado a padres e hijos.
  String get label {
    switch (this) {
      case Difficulty.piedra:
        return 'Piedra';
      case Difficulty.bronce:
        return 'Bronce';
      case Difficulty.plata:
        return 'Plata';
      case Difficulty.oro:
        return 'Oro';
    }
  }

  /// Emoji representativo del nivel.
  String get emoji {
    switch (this) {
      case Difficulty.piedra:
        return '🪨';
      case Difficulty.bronce:
        return '🥉';
      case Difficulty.plata:
        return '🥈';
      case Difficulty.oro:
        return '🥇';
    }
  }

  /// Filas del tablero.
  int get rows {
    switch (this) {
      case Difficulty.piedra:
        return 1;
      case Difficulty.bronce:
        return 2;
      case Difficulty.plata:
        return 2;
      case Difficulty.oro:
        return 4;
    }
  }

  /// Columnas del tablero.
  int get columns {
    switch (this) {
      case Difficulty.piedra:
        return 4;
      case Difficulty.bronce:
        return 4;
      case Difficulty.plata:
        return 5;
      case Difficulty.oro:
        return 5;
    }
  }

  /// Tarjetas por pantalla = FILAS x COLUMNAS.
  int get cardsPerScreen => rows * columns;

  /// Número de fichas sobre las que elegir = número de columnas.
  int get chips => columns;

  /// Texto de rejilla, p. ej. "2 x 4".
  String get gridLabel => '$rows x $columns';

  /// Orden de dificultad para ordenar estadísticas (Piedra primero, Oro último).
  int get order => index;

  static Difficulty fromId(String? id) {
    return Difficulty.values.firstWhere(
      (e) => e.id == id,
      orElse: () => Difficulty.piedra,
    );
  }
}
