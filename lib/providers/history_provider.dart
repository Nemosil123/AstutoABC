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

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/difficulty.dart';
import '../models/game_history.dart';

/// Proveedor del histórico de partidas ("Progreso del peque").
class HistoryProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<GameHistory> _history = <GameHistory>[];
  bool _isLoading = false;

  List<GameHistory> get history => List<GameHistory>.unmodifiable(_history);
  bool get isLoading => _isLoading;

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();
    _history = await _db.history();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEntry(GameHistory entry) async {
    await _db.insertHistory(entry);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await _db.clearHistory();
    await loadHistory();
  }

  /// Mejor tiempo (récord) de una lista, en segundos. `null` si no hay partidas.
  int? bestTimeForList(int listId) {
    int? best;
    for (final e in _history) {
      if (e.listId != listId) continue;
      if (best == null || e.seconds < best) best = e.seconds;
    }
    return best;
  }

  /// Mejor tiempo agrupando por nombre de lista (por si la lista se borró).
  int? bestTimeForListName(String listName) {
    int? best;
    for (final e in _history) {
      if (e.listName != listName) continue;
      if (best == null || e.seconds < best) best = e.seconds;
    }
    return best;
  }

  /// Histórico de evolución ordenado por **Lista**, **Nivel de dificultad**
  /// y **Fecha y Hora** (ascendente: cronológico, para ver la evolución).
  ///
  /// Orden de dificultad: Piedra, Bronce, Plata, Oro.
  List<GameHistory> orderedHistory() {
    final list = List<GameHistory>.of(_history);
    list.sort(compareHistory);
    return list;
  }

  /// Comparador de partidas: lista (nombre) → nivel de dificultad → fecha y hora.
  static int compareHistory(GameHistory a, GameHistory b) {
    final byList = a.listName.compareTo(b.listName);
    if (byList != 0) return byList;

    final byDifficulty = DifficultyX.fromId(a.difficulty)
        .order
        .compareTo(DifficultyX.fromId(b.difficulty).order);
    if (byDifficulty != 0) return byDifficulty;

    return a.playedAt.compareTo(b.playedAt);
  }

  /// Histórico agrupado por lista (nombre).
  ///
  /// Los grupos van ordenados por lista; dentro de cada grupo, por nivel de
  /// dificultad y fecha/hora. El resultado global coincide con [orderedHistory].
  Map<String, List<GameHistory>> groupedByList() {
    final map = <String, List<GameHistory>>{};
    for (final e in orderedHistory()) {
      map.putIfAbsent(e.listName, () => <GameHistory>[]).add(e);
    }
    return map;
  }
}
