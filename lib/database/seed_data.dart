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

import 'package:sqflite/sqflite.dart';

import '../models/list_type.dart';

/// Una lista de fábrica que se precarga la primera vez.
class SeedList {
  const SeedList({
    required this.name,
    required this.type,
    required this.items,
    this.withImages = false,
  });

  /// Nombre visible de la lista.
  final String name;

  /// Tipo de lista (sílabas, palabras o palabras con dibujos).
  final ListType type;

  /// Elementos en el orden en que se precargan.
  final List<String> items;

  /// Si es `true`, cada elemento lleva una imagen con el mismo nombre
  /// (`<texto>.png`) en [SeedData.baseImagesDir].
  final bool withImages;
}

/// Datos precargados de fábrica.
///
/// Se insertan automáticamente la primera vez que la app se abre
/// (cuando la base de datos está vacía).
class SeedData {
  /// Nombre de la carpeta de imágenes incluidas en los assets.
  static const String seedImagesDir = 'assets/seed_images';

  /// Carpeta del proyecto con las imágenes de las palabras
  /// (incluida como asset; el nombre de cada fichero es la palabra).
  static const String baseImagesDir = 'Imagenes_Base';

  /// Extensión de las imágenes de [baseImagesDir].
  static const String baseImageExtension = 'png';

  /// Listas de fábrica: sílabas directas, sílabas inversas, palabras cortas,
  /// pseudopalabras y palabras con dibujo.
  static const List<SeedList> lists = <SeedList>[
    // ------------------------------------------------------------------
    // Sílabas directas
    // ------------------------------------------------------------------
    SeedList(
      name: 'Sílabas directas 1',
      type: ListType.silabas,
      items: <String>[
        'su',
        'so',
        'me',
        'po',
        'pa',
        'pe',
        'pu',
        'sa',
        'si',
        'ma',
        'pi',
        'mu',
        'mo',
        'se',
        'mi',
      ],
    ),
    SeedList(
      name: 'Sílabas directas 2',
      type: ListType.silabas,
      items: <String>[
        'ti',
        'nu',
        'no',
        'ni',
        'le',
        'li',
        'lu',
        'tu',
        'lo',
        'la',
        'ta',
        'te',
        'ne',
        'na',
        'to',
      ],
    ),
    SeedList(
      name: 'Sílabas directas 3',
      type: ListType.silabas,
      items: <String>[
        'be',
        'fa',
        'fi',
        'da',
        'fo',
        'de',
        'bo',
        'bi',
        'fe',
        'do',
        'fu',
        'du',
        'ba',
        'di',
        'bu',
      ],
    ),

    // ------------------------------------------------------------------
    // Sílabas inversas
    // ------------------------------------------------------------------
    SeedList(
      name: 'Sílabas inversas 1',
      type: ListType.silabas,
      items: <String>[
        'ul',
        'is',
        'on',
        'an',
        'us',
        'es',
        'al',
        'el',
        'ol',
        'en',
        'as',
        'os',
        'un',
        'in',
        'il',
      ],
    ),
    SeedList(
      name: 'Sílabas inversas 2',
      type: ListType.silabas,
      items: <String>[
        'ir',
        'ar',
        'id',
        'ad',
        'im',
        'or',
        'em',
        'om',
        'od',
        'ed',
        'er',
        'am',
        'ud',
        'ur',
        'um',
      ],
    ),
    SeedList(
      name: 'Sílabas inversas 3',
      type: ListType.silabas,
      items: <String>[
        'ap',
        'ep',
        'ej',
        'op',
        'az',
        'uz',
        'oj',
        'iz',
        'aj',
        'oz',
        'ij',
        'up',
        'ip',
        'uj',
        'ez',
      ],
    ),

    // ------------------------------------------------------------------
    // Palabras cortas
    // ------------------------------------------------------------------
    SeedList(
      name: 'Palabras cortas 1',
      type: ListType.palabras,
      items: <String>[
        'pala',
        'polo',
        'pula',
        'pato',
        'masa',
        'musa',
        'puso',
        'pelo',
        'piso',
        'paso',
        'pila',
        'misa',
        'peso',
        'mesa',
        'poso',
      ],
    ),
    SeedList(
      name: 'Palabras cortas 2',
      type: ListType.palabras,
      items: <String>[
        'cine',
        'cara',
        'coma',
        'cama',
        'copa',
        'cena',
        'cura',
        'cosa',
        'loma',
        'casa',
        'lapa',
        'cera',
        'capa',
        'lupa',
        'cuna',
      ],
    ),

    // ------------------------------------------------------------------
    // Pseudopalabras
    // ------------------------------------------------------------------
    SeedList(
      name: 'Pseudopalabras 1',
      type: ListType.palabras,
      items: <String>[
        'mepa',
        'nifo',
        'pomu',
        'pimu',
        'pumu',
        'nefo',
        'nofo',
        'pemu',
        'tefa',
        'nufo',
        'nafo',
        'mipa',
        'pamu',
        'mopa',
        'mupa',
      ],
    ),
    SeedList(
      name: 'Pseudopalabras 2',
      type: ListType.palabras,
      items: <String>[
        'bafu',
        'lupi',
        'lipi',
        'supe',
        'lopi',
        'bofu',
        'sepe',
        'befu',
        'sope',
        'bifu',
        'sipe',
        'bufu',
        'lepi',
        'lapi',
        'sape',
      ],
    ),

    // ------------------------------------------------------------------
    // Palabras con dibujo
    // ------------------------------------------------------------------
    SeedList(
      name: 'Palabras cortas 3',
      type: ListType.palabrasConDibujos,
      withImages: true,
      items: <String>[
        'boca',
        'beso',
        'bola',
        'bata',
        'bota',
        'casa',
        'mesa',
        'pato',
        'luna',
        'sopa',
        'bebe',
        'bici',
        'nabo',
        'tubo',
        'lobo',
        'mano',
        'pelo',
        'moto',
        'pera',
        'mapa',
      ],
    ),
  ];

  /// Ruta a la imagen de un elemento de una lista con dibujo.
  static String imagePathFor(String text) =>
      '$baseImagesDir/${text.toLowerCase()}.$baseImageExtension';

  /// Inserta las listas de fábrica si la base de datos está vacía.
  static Future<void> seedIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM lists'),
        ) ??
        0;
    if (count > 0) return;

    await db.transaction((txn) async {
      for (final list in lists) {
        final listId = await _insertList(
          txn,
          name: list.name,
          type: list.type,
        );
        for (var i = 0; i < list.items.length; i++) {
          final text = list.items[i];
          await _insertItem(
            txn,
            listId,
            i,
            text,
            list.withImages ? imagePathFor(text) : null,
          );
        }
      }
    });
  }

  static Future<int> _insertList(
    DatabaseExecutor db, {
    required String name,
    required ListType type,
  }) {
    return db.insert('lists', <String, dynamic>{
      'name': name,
      'type': type.id,
      'is_seed': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<int> _insertItem(
    DatabaseExecutor db,
    int listId,
    int position,
    String text,
    String? imagePath,
  ) {
    return db.insert('items', <String, dynamic>{
      'list_id': listId,
      'position': position,
      'text': text,
      'image_path': imagePath,
    });
  }
}
