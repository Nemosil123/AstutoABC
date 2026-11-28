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

import 'package:flutter_test/flutter_test.dart';
import 'package:lotto_lectoescritura/models/difficulty.dart';
import 'package:lotto_lectoescritura/models/game_history.dart';
import 'package:lotto_lectoescritura/providers/history_provider.dart';

GameHistory entry({
  required String listName,
  required String difficulty,
  required DateTime playedAt,
  int seconds = 10,
}) {
  return GameHistory(
    listId: 1,
    listName: listName,
    playedAt: playedAt,
    letterCase: 'minúsculas',
    difficulty: difficulty,
    seconds: seconds,
    chipCount: 4,
  );
}

void main() {
  test('Ordena por Lista, luego Nivel de dificultad, luego Fecha y Hora', () {
    final t0 = DateTime(2024, 1, 1, 10);
    final t1 = DateTime(2024, 1, 2, 10);
    final t2 = DateTime(2024, 1, 3, 10);

    final input = <GameHistory>[
      entry(listName: 'Animales', difficulty: 'oro', playedAt: t0),
      entry(listName: 'Animales', difficulty: 'piedra', playedAt: t2),
      entry(listName: 'Sílabas', difficulty: 'piedra', playedAt: t0),
      entry(listName: 'Animales', difficulty: 'piedra', playedAt: t0),
      entry(listName: 'Animales', difficulty: 'bronce', playedAt: t1),
      entry(listName: 'Animales', difficulty: 'piedra', playedAt: t1),
    ];

    final sorted = List<GameHistory>.of(input)
      ..sort(HistoryProvider.compareHistory);

    // Lista ascendente: "Animales" antes que "Sílabas".
    expect(sorted.first.listName, 'Animales');
    expect(sorted.last.listName, 'Sílabas');

    final animales = sorted.where((e) => e.listName == 'Animales').toList();
    // Nivel de dificultad: piedra < bronce < plata < oro.
    final diffs =
        animales.map((e) => DifficultyX.fromId(e.difficulty).order).toList();
    final sortedDiffs = List<int>.of(diffs)..sort();
    expect(diffs, sortedDiffs);
    // Dentro de piedra, fecha y hora ascendente (evolución cronológica).
    final piedra = animales.where((e) => e.difficulty == 'piedra').toList();
    expect(piedra.map((e) => e.playedAt).toList(), <DateTime>[t0, t1, t2]);
  });

  test('Dificultad desconocida cuenta como Piedra', () {
    final a =
        entry(listName: 'L', difficulty: 'raro', playedAt: DateTime(2024));
    final b = entry(
        listName: 'L', difficulty: 'piedra', playedAt: DateTime(2024, 1, 2));
    expect(HistoryProvider.compareHistory(a, b), lessThan(0));
  });
}
