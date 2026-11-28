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

/// Registro de una partida completada (histórico de tiempos).
class GameHistory {
  final int? id;
  final int listId;
  final String listName;
  final DateTime playedAt;

  /// Nombre natural del tipo de letra usado (MAYÚSCULAS / minúsculas / Letra Escolar).
  final String letterCase;

  /// Nivel de dificultad de la partida (piedra / bronce / plata / oro).
  final String difficulty;

  /// Tiempo total empleado en segundos.
  final int seconds;

  /// Número de fichas de la partida.
  final int chipCount;

  const GameHistory({
    this.id,
    required this.listId,
    required this.listName,
    required this.playedAt,
    required this.letterCase,
    this.difficulty = 'piedra',
    required this.seconds,
    required this.chipCount,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'list_id': listId,
      'list_name': listName,
      'played_at': playedAt.toIso8601String(),
      'letter_case': letterCase,
      'difficulty': difficulty,
      'seconds': seconds,
      'chip_count': chipCount,
    };
  }

  factory GameHistory.fromMap(Map<String, dynamic> map) {
    return GameHistory(
      id: map['id'] as int?,
      listId: (map['list_id'] as int?) ?? 0,
      listName: (map['list_name'] as String?) ?? '',
      playedAt: DateTime.tryParse((map['played_at'] as String?) ?? '') ??
          DateTime.now(),
      letterCase: (map['letter_case'] as String?) ?? '',
      difficulty: (map['difficulty'] as String?) ?? 'piedra',
      seconds: (map['seconds'] as int?) ?? 0,
      chipCount: (map['chip_count'] as int?) ?? 0,
    );
  }
}
