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

import 'item.dart';
import 'list_type.dart';

/// Una lista guardada por la familia para jugar al lotto.
class LottoList {
  final int? id;
  final String name;
  final ListType type;
  final List<Item> items;
  final bool isSeed;
  final DateTime createdAt;

  const LottoList({
    this.id,
    required this.name,
    required this.type,
    this.items = const <Item>[],
    this.isSeed = false,
    required this.createdAt,
  });

  int get itemCount => items.length;

  bool get canPlay => items.isNotEmpty;

  LottoList copyWith({
    int? id,
    String? name,
    ListType? type,
    List<Item>? items,
    bool? isSeed,
    DateTime? createdAt,
  }) {
    return LottoList(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      items: items ?? this.items,
      isSeed: isSeed ?? this.isSeed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'type': type.id,
      'is_seed': isSeed ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LottoList.fromMap(Map<String, dynamic> map,
      {List<Item> items = const <Item>[]}) {
    return LottoList(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      type: ListTypeX.fromId(map['type'] as String?),
      items: items,
      isSeed: (map['is_seed'] as int?) == 1,
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
