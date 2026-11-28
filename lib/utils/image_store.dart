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

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../database/database_helper.dart';

/// Gestión de imágenes 100% local.
///
/// Las imágenes que la familia elige de la galería se copian al
/// directorio interno de la app para que no haya problemas de permisos
/// ni rutas rotas. Nada se guarda fuera del almacenamiento interno.
class ImageStore {
  /// Ruta interna donde se guardan las imágenes copiadas.
  static Future<String> internalImagesPath() async {
    final dir = await DatabaseHelper.instance.imagesDirectory();
    return dir.path;
  }

  /// Copia una imagen (elegida de la galería) al almacenamiento interno.
  /// Devuelve la ruta interna. Si la imagen ya es interna o es un asset
  /// incluido, la devuelve sin cambios.
  static Future<String> copyImageToInternal(String sourcePath) async {
    if (isAssetPath(sourcePath)) return sourcePath;

    final internalDir = await DatabaseHelper.instance.imagesDirectory();
    final internalRoot = internalDir.path;

    // Ya está guardada en el almacenamiento interno de la app.
    if (p.isWithin(internalRoot, sourcePath) ||
        p.equals(internalRoot, p.dirname(sourcePath))) {
      return sourcePath;
    }

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('No se encuentra la imagen', sourcePath);
    }

    final ext =
        p.extension(sourcePath).isEmpty ? '.png' : p.extension(sourcePath);
    final safeName =
        'img_${DateTime.now().millisecondsSinceEpoch}_${_counter++}${ext.toLowerCase()}';
    final target = p.join(internalRoot, safeName);
    await sourceFile.copy(target);
    return target;
  }

  static int _counter = 0;

  /// ¿La ruta apunta a un recurso incluido en la app (assets)?
  ///
  /// Los assets se declaran en `pubspec.yaml` y se referencian con una ruta
  /// relativa (`assets/...`, `Imagenes_Base/...`); las imágenes elegidas por
  /// la familia se copian a rutas absolutas internas.
  static bool isAssetPath(String path) => !p.isAbsolute(path);

  /// ¿La ruta apunta a un fichero interno ya guardado por la app?
  static bool isInternalPath(String path) =>
      !isAssetPath(path) && p.isAbsolute(path);

  /// Proveedor de imagen adecuado para mostrarla.
  static ImageProvider imageProviderFor(String path) {
    if (isAssetPath(path)) {
      return AssetImage(path);
    }
    return FileImage(File(path));
  }

  /// Widget de imagen listo para usar con marco limpio.
  static Widget imageWidget(String path, {BoxFit fit = BoxFit.contain}) {
    return Image(
      image: imageProviderFor(path),
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.image_outlined, color: Colors.grey),
      ),
    );
  }
}
