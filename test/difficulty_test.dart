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

void main() {
  test('Hay 4 niveles: Piedra, Bronce, Plata, Oro', () {
    expect(Difficulty.values, <Difficulty>[
      Difficulty.piedra,
      Difficulty.bronce,
      Difficulty.plata,
      Difficulty.oro
    ]);
    expect(Difficulty.piedra.label, 'Piedra');
    expect(Difficulty.bronce.label, 'Bronce');
    expect(Difficulty.plata.label, 'Plata');
    expect(Difficulty.oro.label, 'Oro');
  });

  test('Rejilla FILAS x COLUMNAS por nivel', () {
    expect((Difficulty.piedra.rows, Difficulty.piedra.columns), (1, 4));
    expect((Difficulty.bronce.rows, Difficulty.bronce.columns), (2, 4));
    expect((Difficulty.plata.rows, Difficulty.plata.columns), (2, 5));
    expect((Difficulty.oro.rows, Difficulty.oro.columns), (4, 5));
  });

  test('Tarjetas por pantalla = filas x columnas; más tarjetas por nivel', () {
    expect(Difficulty.piedra.cardsPerScreen, 4);
    expect(Difficulty.bronce.cardsPerScreen, 8);
    expect(Difficulty.plata.cardsPerScreen, 10);
    expect(Difficulty.oro.cardsPerScreen, 20);
  });

  test('Número de fichas sobre las que elegir = número de columnas', () {
    expect(Difficulty.piedra.chips, Difficulty.piedra.columns);
    expect(Difficulty.bronce.chips, Difficulty.bronce.columns);
    expect(Difficulty.plata.chips, Difficulty.plata.columns);
    expect(Difficulty.oro.chips, Difficulty.oro.columns);
    expect(Difficulty.piedra.chips, 4);
    expect(Difficulty.bronce.chips, 4);
    expect(Difficulty.plata.chips, 5);
    expect(Difficulty.oro.chips, 5);
  });

  test('Orden de dificultad Piedra < Bronce < Plata < Oro', () {
    expect(Difficulty.piedra.order, 0);
    expect(Difficulty.bronce.order, 1);
    expect(Difficulty.plata.order, 2);
    expect(Difficulty.oro.order, 3);
  });

  test('fromId reconstruye el nivel; desconocido -> Piedra', () {
    expect(DifficultyX.fromId('oro'), Difficulty.oro);
    expect(DifficultyX.fromId('piedra'), Difficulty.piedra);
    expect(DifficultyX.fromId(null), Difficulty.piedra);
    expect(DifficultyX.fromId('inexistente'), Difficulty.piedra);
  });
}
