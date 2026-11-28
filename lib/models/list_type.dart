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

/// Tipo de lista de juego.
enum ListType {
  /// Solo sílabas (MA, ME, MI...).
  silabas,

  /// Solo palabras (MESA, LUNA...).
  palabras,

  /// Palabras con su dibujo (imagen elegida por la familia).
  palabrasConDibujos,
}

extension ListTypeX on ListType {
  String get id {
    switch (this) {
      case ListType.silabas:
        return 'silabas';
      case ListType.palabras:
        return 'palabras';
      case ListType.palabrasConDibujos:
        return 'palabras_con_dibujos';
    }
  }

  /// Nombre natural para mostrar en las tarjetas.
  String get label {
    switch (this) {
      case ListType.silabas:
        return 'Sílabas';
      case ListType.palabras:
        return 'Palabras';
      case ListType.palabrasConDibujos:
        return 'Palabras con dibujos';
    }
  }

  /// Icono representativo (sin texto técnico).
  String get emoji {
    switch (this) {
      case ListType.silabas:
        return '🔤';
      case ListType.palabras:
        return '📝';
      case ListType.palabrasConDibujos:
        return '🖼️';
    }
  }

  /// ¿Cada elemento lleva una imagen?
  bool get hasImages => this == ListType.palabrasConDibujos;

  /// ¿Es una lista de solo texto (sílabas o palabras)?
  bool get isTextOnly => !hasImages;

  static ListType fromId(String? id) {
    return ListType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ListType.palabras,
    );
  }
}
