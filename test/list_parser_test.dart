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
import 'package:lotto_lectoescritura/utils/list_parser.dart';

void main() {
  test('Separa por comas y recorta espacios', () {
    expect(parseCommaSeparatedList('gato, perro, vaca'),
        <String>['gato', 'perro', 'vaca']);
    expect(parseCommaSeparatedList('  gato ,perro ,   vaca  '),
        <String>['gato', 'perro', 'vaca']);
  });

  test('Sílabas separadas por comas', () {
    expect(parseCommaSeparatedList('ma, me, mi, mo, mu'),
        <String>['ma', 'me', 'mi', 'mo', 'mu']);
  });

  test('Descarta elementos vacíos (comas seguidas, iniciales/finales, líneas)',
      () {
    expect(
        parseCommaSeparatedList(',gato,, perro,,'), <String>['gato', 'perro']);
    expect(parseCommaSeparatedList(''), isEmpty);
    expect(parseCommaSeparatedList('   '), isEmpty);
    expect(parseCommaSeparatedList(',,,'), isEmpty);
    expect(parseCommaSeparatedList('gato,\nperro,\n vaca'),
        <String>['gato', 'perro', 'vaca']);
  });

  test('Mantiene el orden y no modifica mayúsculas/minúsculas', () {
    expect(parseCommaSeparatedList('Gato, PERRO, vAcA'),
        <String>['Gato', 'PERRO', 'vAcA']);
  });
}
