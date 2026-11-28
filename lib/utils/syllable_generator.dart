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

/// Generador automático de sílabas y pseudopalabras (sin imágenes).
///
/// Pensado para padres y educadores: elige consonantes y vocales y genera
/// sílabas de 2 o 3 letras o pseudopalabras inventadas.
class SyllableGenerator {
  SyllableGenerator._();

  /// Consonantes disponibles para marcar.
  static const List<String> availableConsonants = <String>[
    'B',
    'C',
    'D',
    'F',
    'G',
    'J',
    'L',
    'M',
    'N',
    'Ñ',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'V',
    'X',
    'Z',
  ];

  /// Consonantes seleccionadas por defecto (las primeras que se trabajan).
  static const List<String> defaultConsonants = <String>[
    'M',
    'P',
    'S',
    'L',
    'T',
    'D',
    'N'
  ];

  /// Vocales disponibles.
  static const List<String> availableVowels = <String>['A', 'E', 'I', 'O', 'U'];

  /// Número máximo de letras de una pseudopalabra.
  static const int maxWordLength = 10;

  /// Sílaba más corta (2) y más larga (3).
  static const int minSyllableLength = 2;
  static const int maxSyllableLength = 3;

  /// Genera sílabas para cada consonante + vocal elegidas.
  ///
  /// **Sílaba de 2 letras:** consonante + vocal (MA, PA, SI...).
  ///
  /// **Sílaba de 3 letras** ([syllableLength] = 3): patrón CVC, p. ej. MAS, PAT...
  ///
  /// **Pseudosilabas** ([pseudoSyllables]): al marcarlo, la vocal puede
  /// aparecer al principio o al final al azar (MA o AM, PE o EP...); con
  /// sílabas de 3 letras se aleatoriza también la disposición.
  static List<String> generateSyllables({
    required Set<String> consonants,
    required Set<String> vowels,
    int syllableLength = 2, // 2 o 3 letras
    bool pseudoSyllables = false,
    Random? random,
  }) {
    final rng = random ?? Random();
    final length = syllableLength >= maxSyllableLength
        ? maxSyllableLength
        : minSyllableLength;
    final result = <String>[];
    final orderedConsonants = _ordered(consonants, availableConsonants);
    final orderedVowels = _ordered(vowels, availableVowels);

    if (orderedConsonants.isEmpty || orderedVowels.isEmpty) return <String>[];

    for (final c in orderedConsonants) {
      for (final v in orderedVowels) {
        if (length == maxSyllableLength) {
          // sílaba de 3 letras
          final extra =
              orderedConsonants[rng.nextInt(orderedConsonants.length)];
          result.add(_makeThree(c, v, extra, pseudoSyllables, rng));
        } else if (pseudoSyllables && rng.nextBool()) {
          // pseudosilaba de 2 letras: vocal al principio
          result.add('$v$c');
        } else {
          // sílaba directa de 2 letras: vocal al final
          result.add('$c$v');
        }
      }
    }
    return result;
  }

  /// Genera pseudopalabras inventadas combinando sílabas al azar.
  ///
  /// [wordLength]: número de letras de cada pseudopalabra (entre 2 y
  /// [maxWordLength] = 10).
  /// [count]: cuántas pseudopalabras generar (p. ej. 20 o 30 de golpe).
  /// [pseudoSyllables]: usa sílabas con la vocal al principio o al final.
  static List<String> generatePseudoWords({
    required Set<String> consonants,
    required Set<String> vowels,
    required int wordLength, // número de letras (máx. 10)
    required int count,
    bool pseudoSyllables = false,
    Random? random,
  }) {
    final rng = random ?? Random();
    final len = wordLength < minSyllableLength
        ? minSyllableLength
        : (wordLength > maxWordLength ? maxWordLength : wordLength);
    if (count <= 0) return <String>[];

    final syllables = generateSyllables(
      consonants: consonants,
      vowels: vowels,
      syllableLength: minSyllableLength,
      pseudoSyllables: pseudoSyllables,
      random: rng,
    );
    if (syllables.isEmpty) return <String>[];

    final vowelSet = _ordered(vowels, availableVowels).toSet();

    final result = <String>{};
    var attempts = 0;
    final attemptsLimit = count * 60 + 200;
    while (result.length < count && attempts < attemptsLimit) {
      attempts++;
      // concatena sílabas hasta tener al menos `len` letras
      var word = '';
      while (word.length < len) {
        word += syllables[rng.nextInt(syllables.length)];
      }
      word = word.substring(0, len);
      // garantiza al menos una vocal
      if (!word.split('').any(vowelSet.contains)) {
        final pos = rng.nextInt(word.length);
        final v =
            _ordered(vowels, availableVowels)[rng.nextInt(vowelSet.length)];
        word = word.replaceRange(pos, pos + 1, v);
      }
      result.add(word);
    }

    final list = result.toList()..shuffle(rng);
    return list;
  }

  /// Mantiene compatibilidad: pseudopalabras de 2 sílabas.
  static List<String> generateTwoSyllableWords({
    required Set<String> consonants,
    required Set<String> vowels,
    required int count,
    bool pseudoSyllables = false,
    Random? random,
  }) {
    return generatePseudoWords(
      consonants: consonants,
      vowels: vowels,
      wordLength: 4,
      count: count,
      pseudoSyllables: pseudoSyllables,
      random: random,
    );
  }

  static String _makeThree(
      String c, String v, String extra, bool pseudo, Random rng) {
    if (!pseudo) return '$c$v$extra'; // CVC
    // pseudosilaba de 3 letras: disposición aleatoria, siempre una vocal
    final patterns = <String>[
      '$c$v$extra', // CVC
      '$extra$c$v', // CCV
      '$v$c$extra', // VCC
      '$v$extra$c', // VCC
      '$c$extra$v', // CCV
      '$extra$v$c', // CVC
    ];
    return patterns[rng.nextInt(patterns.length)];
  }

  static List<String> _ordered(Set<String> chosen, List<String> order) {
    final copy = chosen.toList();
    copy.sort((a, b) {
      final ia = order.indexOf(a);
      final ib = order.indexOf(b);
      return ia.compareTo(ib);
    });
    return copy;
  }
}

/// Modos del generador automático.
enum GeneratorMode { syllables, pseudoWords }

extension GeneratorModeX on GeneratorMode {
  String get label {
    switch (this) {
      case GeneratorMode.syllables:
        return 'Sílabas';
      case GeneratorMode.pseudoWords:
        return 'Pseudopalabras';
    }
  }
}
