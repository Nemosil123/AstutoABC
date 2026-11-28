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

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/game_history.dart';
import '../models/item.dart';
import '../models/list_type.dart';
import '../models/lotto_list.dart';
import 'seed_data.dart';

/// Acceso 100% local a la base de datos (sqflite) y a los ficheros
/// internos de la app (path_provider).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const int _dbVersion = 2;
  static const String _dbName = 'lotto_lectoescritura.db';

  Database? _database;
  Future<Database>? _opening;

  /// Directorio interno donde se copian las imágenes elegidas por la familia.
  Future<Directory> imagesDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'images'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    _opening ??= _open();
    return _opening!;
  }

  Future<Database> _open() async {
    final docs = await getApplicationDocumentsDirectory();
    final dbPath = p.join(docs.path, _dbName);
    final db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE lists (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            is_seed INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            list_id INTEGER NOT NULL,
            position INTEGER NOT NULL DEFAULT 0,
            text TEXT NOT NULL,
            image_path TEXT,
            FOREIGN KEY (list_id) REFERENCES lists (id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            list_id INTEGER NOT NULL,
            list_name TEXT NOT NULL,
            played_at TEXT NOT NULL,
            letter_case TEXT NOT NULL,
            difficulty TEXT NOT NULL DEFAULT 'piedra',
            seconds INTEGER NOT NULL DEFAULT 0,
            chip_count INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await SeedData.seedIfEmpty(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // v1 -> v2: añade el nivel de dificultad al histórico.
        if (oldVersion < 2) {
          await db.execute(
              "ALTER TABLE history ADD COLUMN difficulty TEXT NOT NULL DEFAULT 'piedra'");
        }
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    _database = db;
    return db;
  }

  // ------------------------------------------------------------------
  // Listas
  // ------------------------------------------------------------------

  Future<List<LottoList>> lists() async {
    final db = await database;
    final listRows = await db.query('lists', orderBy: 'created_at ASC, id ASC');
    final result = <LottoList>[];
    for (final row in listRows) {
      final listId = row['id'] as int;
      final items = await itemsForList(listId);
      result.add(LottoList.fromMap(row, items: items));
    }
    return result;
  }

  Future<LottoList?> listById(int id) async {
    final db = await database;
    final rows = await db.query('lists',
        where: 'id = ?', whereArgs: <dynamic>[id], limit: 1);
    if (rows.isEmpty) return null;
    return LottoList.fromMap(rows.first, items: await itemsForList(id));
  }

  Future<List<Item>> itemsForList(int listId) async {
    final db = await database;
    final rows = await db.query(
      'items',
      where: 'list_id = ?',
      whereArgs: <dynamic>[listId],
      orderBy: 'position ASC, id ASC',
    );
    return rows.map(Item.fromMap).toList();
  }

  Future<int> insertList({
    required String name,
    required ListType type,
    required List<Item> items,
  }) async {
    final db = await database;
    return db.transaction((txn) async {
      final listId = await txn.insert('lists', <String, dynamic>{
        'name': name,
        'type': type.id,
        'is_seed': 0,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        await txn.insert('items', <String, dynamic>{
          'list_id': listId,
          'position': i,
          'text': item.text,
          'image_path': item.imagePath,
        });
      }
      return listId;
    });
  }

  Future<void> updateList({
    required int id,
    required String name,
    required ListType type,
    required List<Item> items,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'lists',
        <String, dynamic>{'name': name, 'type': type.id},
        where: 'id = ?',
        whereArgs: <dynamic>[id],
      );
      await txn.delete('items', where: 'list_id = ?', whereArgs: <dynamic>[id]);
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        await txn.insert('items', <String, dynamic>{
          'list_id': id,
          'position': i,
          'text': item.text,
          'image_path': item.imagePath,
        });
      }
    });
  }

  Future<void> deleteList(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('items', where: 'list_id = ?', whereArgs: <dynamic>[id]);
      await txn.delete('lists', where: 'id = ?', whereArgs: <dynamic>[id]);
    });
  }

  // ------------------------------------------------------------------
  // Histórico ("Progreso del peque")
  // ------------------------------------------------------------------

  Future<int> insertHistory(GameHistory entry) async {
    final db = await database;
    return db.insert('history', entry.toMap()..remove('id'));
  }

  Future<List<GameHistory>> history() async {
    final db = await database;
    final rows = await db.query('history', orderBy: 'played_at DESC, id DESC');
    return rows.map(GameHistory.fromMap).toList();
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('history');
  }
}
