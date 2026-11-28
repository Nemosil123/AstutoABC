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

/// Un elemento (ficha) de una lista: una sílaba, una palabra y, si la lista
/// es de "palabras con dibujos", la ruta a su imagen.
class Item {
  final int? id;
  final int listId;
  final int position;
  final String text;

  /// Ruta a la imagen: interna de la app (fichero) o incluida en los assets.
  /// `null` para listas de solo texto.
  final String? imagePath;

  const Item({
    this.id,
    required this.listId,
    required this.position,
    required this.text,
    this.imagePath,
  });

  /// Clave estable para emparejar la ficha con su casilla destino.
  String get matchKey => 'item_${id ?? text}_$position';

  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;

  Item copyWith({
    int? id,
    int? listId,
    int? position,
    String? text,
    String? imagePath,
    bool clearImage = false,
  }) {
    return Item(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      position: position ?? this.position,
      text: text ?? this.text,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'list_id': listId,
      'position': position,
      'text': text,
      'image_path': imagePath,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      listId: (map['list_id'] as int?) ?? 0,
      position: (map['position'] as int?) ?? 0,
      text: (map['text'] as String?) ?? '',
      imagePath: map['image_path'] as String?,
    );
  }
}
