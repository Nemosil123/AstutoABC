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

/// Información legal de **Astuto ABC**: autoría y licencia.
///
/// La aplicación es software libre bajo **GNU GPL v3** (o MIT, a elección).
/// El texto completo de la licencia GNU GPL v3 está en el fichero `LICENSE`
/// incluido con el programa.
class AppLicense {
  AppLicense._();

  /// Nombre de la aplicación.
  static const String appName = 'Astuto ABC';

  /// Versión de la aplicación.
  static const String appVersion = '1.0.0';

  /// Nombre + versión, p. ej. `Astuto ABC 1.0.0`.
  static const String appNameAndVersion = '$appName $appVersion';

  /// Autoría explícita.
  static const String author = 'Creado por Jorge Maganto © 2026';

  /// Contacto del autor.
  static const String authorEmail = 'jmaganto@hotmail.com';

  /// Tipo de licencia.
  static const String licenseType =
      'Software libre bajo licencia GNU GPL v3 (o MIT)';

  /// Repositorio del proyecto.
  static const String repoUrl = 'https://github.com/Nemosil123/AstutoABC';

  /// Nombre del fichero de licencia incluido con el programa.
  static const String licenseFileName = 'LICENSE';

  /// Aviso de licencia GNU GPL v3 que acompaña al programa.
  static const String licenseNotice = '''
Este programa es software libre: puedes redistribuirlo y/o modificarlo
bajo los términos de la Licencia Pública General de GNU publicada por
la Free Software Foundation, ya sea la versión 3 de la Licencia, o
(a tu elección) cualquier versión posterior.

Este programa se distribuye con la esperanza de que sea útil,
pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
para más detalles (archivo LICENSE incluido con este programa).''';
}
