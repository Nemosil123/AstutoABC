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

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/difficulty.dart';
import '../models/item.dart';
import '../models/letter_case.dart';
import '../models/lotto_list.dart';
import '../utils/sound_effects.dart';

/// Lógica de una partida de Lotto.
///
/// - Si la lista tiene más de [maxChips] elementos, elige [maxChips] al azar.
/// - Si tiene [maxChips] o menos, usa todos en orden aleatorio.
/// - El nivel de dificultad decide el tamaño del tablero (FILAS x COLUMNAS):
///   Piedra 1x4, Bronce 2x4, Plata 2x5, Oro 4x5.
/// - Por pantalla se muestran FILAS x COLUMNAS tarjetas.
/// - La bandeja tiene siempre COLUMNAS fichas sobre las que elegir; cuando se
///   agota se repone con fichas de tarjetas aún no emparejadas.
/// - La bandeja se baraja de forma distinta a las casillas (nunca misma columna).
class GameController extends ChangeNotifier {
  GameController({
    required this.list,
    required this.letterCase,
    required this.difficulty,
    required this.onFinish,
    Random? random,
  }) : _random = random ?? Random();

  final LottoList list;
  final LetterCase letterCase;
  final Difficulty difficulty;

  /// Se llama al completar la última ficha: (segundos, número de fichas).
  final Future<void> Function(int seconds, int chipCount) onFinish;

  static const int maxChips = 20;

  final Random _random;

  final List<Item> _deck = <Item>[];
  final List<Item> _targets = <Item>[];
  List<Item?> _tray = <Item?>[];
  final Set<String> _matchedKeys = <String>{};
  final Set<String> _justMatched = <String>{};

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  Timer? _flashTimer;

  int _roundIndex = 0;
  bool _advancing = false;
  bool _finished = false;
  bool _started = false;

  // ------------------------------------------------------------------
  // Estado público
  // ------------------------------------------------------------------

  bool get started => _started;
  bool get finished => _finished;
  bool get advancing => _advancing;

  int get totalChips => _deck.length;
  int get matchedTotal => _matchedKeys.length;

  /// Filas del tablero actual.
  int get rows => difficulty.rows;

  /// Columnas del tablero actual.
  int get columns => difficulty.columns;

  /// Tarjetas por pantalla (FILAS x COLUMNAS).
  int get cardsPerScreen => difficulty.cardsPerScreen;

  /// Número de fichas en la bandeja sobre las que elegir (= columnas).
  int get traySize => columns;

  int get roundCount {
    if (_deck.isEmpty) return 0;
    return (_deck.length + cardsPerScreen - 1) ~/ cardsPerScreen;
  }

  /// Índice de pantalla actual (0-based).
  int get currentRound => _roundIndex;

  /// Número de pantalla actual para mostrar (1-based).
  int get currentRoundDisplay => _roundIndex + 1;

  /// Casillas de la pantalla actual.
  List<Item> get targets => List<Item>.unmodifiable(_targets);

  /// Huecos de la bandeja inferior (ancho 1/columnas; posición original).
  ///
  /// Un hueco pasa a `null` cuando su ficha se ha colocado, sin que el
  /// resto de fichas cambie de sitio; se repone cuando la bandeja se agota.
  List<Item?> get tray => List<Item?>.unmodifiable(_tray);

  bool isMatched(Item item) => _matchedKeys.contains(item.matchKey);
  bool isJustMatched(Item item) => _justMatched.contains(item.matchKey);

  bool get isRoundComplete => _targets.isNotEmpty && _targets.every(isMatched);

  int get elapsedSeconds => _stopwatch.elapsed.inSeconds;

  /// Tamaño de la ronda actual (FILAS x COLUMNAS, salvo la última que puede ser menos).
  int get currentRoundSize => _targets.length;

  // ------------------------------------------------------------------
  // Ciclo de vida
  // ------------------------------------------------------------------

  void start() {
    if (_started) return;
    _started = true;

    final source = list.items.where((e) => e.text.trim().isNotEmpty).toList();
    _deck
      ..clear()
      ..addAll(source);

    // Si hay más de maxChips elementos, se eligen maxChips al azar para esta partida.
    if (_deck.length > maxChips) {
      _deck.shuffle(_random);
      _deck.removeRange(maxChips, _deck.length);
    } else {
      _deck.shuffle(_random); // maxChips o menos: todos, en orden aleatorio.
    }

    _matchedKeys.clear();
    _justMatched.clear();
    _roundIndex = 0;
    _advancing = false;
    _finished = false;

    _stopwatch
      ..reset()
      ..start();

    _ticker?.cancel();
    _ticker =
        Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());

    _startRound(0);
    notifyListeners();
  }

  void _startRound(int index) {
    _roundIndex = index;
    _targets
      ..clear()
      ..addAll(_deck.skip(index * cardsPerScreen).take(cardsPerScreen));

    _advancing = false;
    _fillTray();
  }

  /// Llena la bandeja con COLUMNAS fichas de tarjetas aún no emparejadas.
  ///
  /// Las fichas se eligen **al azar entre todas** las tarjetas de la pantalla
  /// (todas las FILAS x COLUMNAS no emparejadas), no por filas en orden.
  void _fillTray() {
    final unmatched = _targets.where((t) => !isMatched(t)).toList();

    // Elección aleatoria entre todas las tarjetas, no fila a fila.
    unmatched.shuffle(_random);
    final chips = unmatched.take(columns).toList();

    _tray = List<Item?>.filled(columns, null);
    final ordered = _deranged(chips);
    for (var i = 0; i < ordered.length; i++) {
      _tray[i] = ordered[i];
    }
  }

  /// Repone la bandeja si se ha agotado y aún quedan tarjetas sin emparejar.
  void _refillTrayIfNeeded() {
    if (_tray.any((e) => e != null)) return; // quedan fichas en la bandeja
    if (_targets.every(isMatched)) return; // ronda completa: avanza aparte
    _fillTray();
    notifyListeners();
  }

  /// Reinicia la partida con nueva barajada (misma lista, tipo de letra y nivel).
  void restart() {
    _ticker?.cancel();
    _flashTimer?.cancel();
    _stopwatch.reset();
    _started = false;
    _deck.clear();
    _targets.clear();
    _tray = <Item?>[];
    _matchedKeys.clear();
    _justMatched.clear();
    _roundIndex = 0;
    _advancing = false;
    _finished = false;
    start();
  }

  // ------------------------------------------------------------------
  // Interacción
  // ------------------------------------------------------------------

  /// ¿Se puede soltar [chip] sobre [target]?
  bool canAccept(Item chip, Item target) {
    if (_advancing || _finished) return false;
    if (isMatched(target)) return false;
    return chip.matchKey == target.matchKey;
  }

  /// Se ha soltado [chip] sobre su casilla correcta [target].
  Future<void> onCorrectDrop(Item chip, Item target) async {
    if (!canAccept(chip, target)) return;

    _matchedKeys.add(target.matchKey);
    // Vacía el hueco original sin reacomodar el resto de la bandeja.
    for (var i = 0; i < _tray.length; i++) {
      if (_tray[i]?.matchKey == chip.matchKey) {
        _tray[i] = null;
        break;
      }
    }
    _justMatched.add(target.matchKey);
    notifyListeners();

    unawaited(SoundEffects.instance.playAcierto());

    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 550), () {
      _justMatched.remove(target.matchKey);
      notifyListeners();
    });

    if (isRoundComplete) {
      await _onRoundComplete();
    } else {
      _refillTrayIfNeeded();
    }
  }

  /// Sonido suave de error cuando se suelta en una casilla incorrecta.
  void onWrongDrop() {
    if (_advancing || _finished) return;
    unawaited(SoundEffects.instance.playError());
  }

  Future<void> _onRoundComplete() async {
    if (_advancing || _finished) return;
    _advancing = true;
    notifyListeners();

    // Sonido de ronda completada + pausa automática de 1 segundo.
    unawaited(SoundEffects.instance.playPantalla());
    await Future<void>.delayed(const Duration(seconds: 1));
    if (_finished) return;

    if (_roundIndex + 1 >= roundCount) {
      await _finish();
    } else {
      _startRound(_roundIndex + 1);
      notifyListeners();
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _advancing = true;
    _stopwatch.stop();
    _ticker?.cancel();

    final seconds = elapsedSeconds;
    final chipCount = totalChips;
    notifyListeners();

    // Sonido de victoria + aplausos / celebración final.
    unawaited(SoundEffects.instance.playVictoria());
    unawaited(SoundEffects.instance.playAplausos());

    await onFinish(seconds, chipCount);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _flashTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // Barajado sin coincidencia de columna (permutación sin puntos fijos)
  // ------------------------------------------------------------------

  /// Baraja las fichas evitando que una ficha caiga en la misma columna
  /// que su casilla destino. Best-effort con fallback determinista.
  List<Item> _deranged(List<Item> chips) {
    final n = chips.length;
    if (n < 2) return List<Item>.of(chips);

    final result = List<Item>.of(chips);
    var attempts = 0;
    do {
      result.shuffle(_random);
      attempts++;
    } while (_hasFixedPoint(result) && attempts < 60);

    if (_hasFixedPoint(result)) {
      // Fallback determinista: rotar una posición (n>=2 nunca coincide todo).
      final original = List<Item>.of(result);
      for (var i = 0; i < n; i++) {
        result[i] = original[(i + 1) % n];
      }
    }

    return result;
  }

  bool _hasFixedPoint(List<Item> chips) {
    for (var i = 0; i < chips.length; i++) {
      if (_targetColumn(chips[i]) == i) return true;
    }
    return false;
  }

  /// Columna (0-based) de la casilla destino de [chip] en el tablero actual.
  int _targetColumn(Item chip) {
    final index = _targets.indexWhere((t) => t.matchKey == chip.matchKey);
    if (index < 0) return -1;
    return index % columns;
  }
}
