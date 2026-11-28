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

// Utilidades para procesar listas de palabras/sílabas pegadas por el usuario.

/// Procesa un texto con una lista de palabras o sílabas **separadas por comas**.
///
/// - Separa por comas.
/// - Recorta espacios en blanco (incluidos saltos de línea) alrededor de cada elemento.
/// - Descarta elementos vacíos (comas seguidas, comas iniciales/finales, líneas vacías...).
///
/// Devuelve la lista de elementos a añadir, en el orden en que aparecen.
List<String> parseCommaSeparatedList(String input) {
  return input
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();
}
