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
import '../models/item.dart';
import '../models/list_type.dart';
import '../models/lotto_list.dart';

/// Proveedor de "Mis Listas".
class ListsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<LottoList> _lists = <LottoList>[];
  bool _isLoading = false;

  List<LottoList> get lists => List<LottoList>.unmodifiable(_lists);
  bool get isLoading => _isLoading;

  Future<void> loadLists() async {
    _isLoading = true;
    notifyListeners();
    _lists = await _db.lists();
    _isLoading = false;
    notifyListeners();
  }

  LottoList? byId(int id) {
    for (final list in _lists) {
      if (list.id == id) return list;
    }
    return null;
  }

  Future<int> createList({
    required String name,
    required ListType type,
    required List<Item> items,
  }) async {
    final id = await _db.insertList(name: name, type: type, items: items);
    await loadLists();
    return id;
  }

  Future<void> updateList({
    required int id,
    required String name,
    required ListType type,
    required List<Item> items,
  }) async {
    await _db.updateList(id: id, name: name, type: type, items: items);
    await loadLists();
  }

  Future<void> deleteList(int id) async {
    await _db.deleteList(id);
    await loadLists();
  }

  Future<void> reload() => loadLists();
}
