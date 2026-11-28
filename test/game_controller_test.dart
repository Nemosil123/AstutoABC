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

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotto_lectoescritura/models/difficulty.dart';
import 'package:lotto_lectoescritura/models/item.dart';
import 'package:lotto_lectoescritura/models/list_type.dart';
import 'package:lotto_lectoescritura/models/lotto_list.dart';
import 'package:lotto_lectoescritura/models/letter_case.dart';
import 'package:lotto_lectoescritura/providers/game_controller.dart';
import 'package:lotto_lectoescritura/utils/sound_effects.dart';

LottoList makeList(int count) {
  return LottoList(
    id: 1,
    name: 'Test',
    type: ListType.palabras,
    createdAt: DateTime(2024),
    items: <Item>[
      for (var i = 0; i < count; i++)
        Item(id: i, listId: 1, position: i, text: 'w$i'),
    ],
  );
}

GameController makeController(LottoList list, Difficulty difficulty,
    {Random? random}) {
  return GameController(
    list: list,
    letterCase: LetterCase.lower,
    difficulty: difficulty,
    onFinish: (seconds, chipCount) async {},
    random: random,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Sin plugin de audio en tests: silencia los canales de audioplayers.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    Future<Object?> noop(MethodCall call) async => null;
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), noop);
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), noop);
    SoundEffects.instance.enabled = false;
  });

  test('Piedra: tablero 1x4, 4 tarjetas, 4 fichas', () {
    final c = makeController(makeList(8), Difficulty.piedra)..start();
    expect(c.rows, 1);
    expect(c.columns, 4);
    expect(c.cardsPerScreen, 4);
    expect(c.targets.length, 4);
    expect(c.tray.length, 4);
    expect(c.tray.where((e) => e != null).length, 4);
    expect(c.traySize, 4);
    c.dispose();
  });

  test('Bronce: tablero 2x4, 8 tarjetas por pantalla, 4 fichas', () {
    final c = makeController(makeList(8), Difficulty.bronce)..start();
    expect(c.rows, 2);
    expect(c.columns, 4);
    expect(c.cardsPerScreen, 8);
    expect(c.targets.length, 8);
    expect(c.tray.length, 4);
    expect(c.roundCount, 1);
    c.dispose();
  });

  test('Plata: tablero 2x5, 10 tarjetas, 5 fichas', () {
    final c = makeController(makeList(20), Difficulty.plata)..start();
    expect(c.rows, 2);
    expect(c.columns, 5);
    expect(c.cardsPerScreen, 10);
    expect(c.targets.length, 10);
    expect(c.tray.length, 5);
    expect(c.roundCount, 2);
    c.dispose();
  });

  test('Oro: tablero 4x5, 20 tarjetas, 5 fichas', () {
    final c = makeController(makeList(20), Difficulty.oro)..start();
    expect(c.rows, 4);
    expect(c.columns, 5);
    expect(c.cardsPerScreen, 20);
    expect(c.targets.length, 20);
    expect(c.tray.length, 5);
    expect(c.roundCount, 1);
    c.dispose();
  });

  test('La bandeja se repone cuando se agota (Bronce 2x4)', () async {
    final c = makeController(makeList(8), Difficulty.bronce)..start();

    // Coloca correctamente las 4 fichas de la primera bandeja (las que haya).
    final current = c.tray.where((e) => e != null).cast<Item>().toList();
    for (final chip in current) {
      final target = c.targets.firstWhere((t) => t.matchKey == chip.matchKey);
      await c.onCorrectDrop(chip, target);
    }

    expect(c.matchedTotal, 4);
    // Bandeja repuesta con las 4 tarjetas restantes.
    expect(c.tray.length, 4);
    expect(c.tray.where((e) => e != null).length, 4);
    expect(c.isRoundComplete, isFalse);
    c.dispose();
  });

  test('Número de fichas sobre las que elegir == columnas en todos los niveles',
      () {
    for (final d in Difficulty.values) {
      final c = makeController(makeList(d.cardsPerScreen), d)..start();
      expect(c.tray.length, d.columns, reason: 'nivel ${d.label}');
      expect(c.tray.where((e) => e != null).length, d.columns,
          reason: 'nivel ${d.label}');
      c.dispose();
    }
  });

  test('Piedra barajada: nunca misma columna (nunca punto fijo)', () {
    final c = makeController(makeList(20), Difficulty.piedra)..start();
    final targets = c.targets;
    for (var slot = 0; slot < c.tray.length; slot++) {
      final chip = c.tray[slot];
      if (chip == null) continue;
      final targetIndex =
          targets.indexWhere((t) => t.matchKey == chip.matchKey);
      if (targetIndex < 0) continue;
      expect(targetIndex % c.columns, isNot(slot));
    }
    c.dispose();
  });

  test('Fichas aleatorias entre TODAS las cartas (no fila a fila)', () {
    // Bronce 2x4: 8 tarjetas; 4 fichas al azar entre todas, no primero la fila 0.
    final c = makeController(makeList(8), Difficulty.bronce, random: Random(1))
      ..start();

    final chipKeys =
        c.tray.where((e) => e != null).map((e) => e!.matchKey).toSet();
    final firstRowKeys =
        c.targets.take(c.columns).map((t) => t.matchKey).toSet();
    final secondRowKeys = c.targets
        .skip(c.columns)
        .take(c.columns)
        .map((t) => t.matchKey)
        .toSet();

    expect(chipKeys.length, c.columns); // 4 fichas
    // No son "todas las de la primera fila" ni "todas las de la segunda fila".
    expect(chipKeys, isNot(equals(firstRowKeys)));
    expect(chipKeys, isNot(equals(secondRowKeys)));
    // Al menos una ficha de fuera de la primera fila.
    expect(chipKeys.difference(firstRowKeys), isNotEmpty);
    c.dispose();
  });
}
