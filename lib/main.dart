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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'database/database_helper.dart';
import 'utils/sound_effects.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientación bloqueada en horizontal (landscape), pensada para tablets.
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Pantalla completa infantil, sin distracciones.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Inicializa la base de datos local y precarga los datos de fábrica.
  await DatabaseHelper.instance.database;

  // Prepara los efectos de sonido.
  await SoundEffects.instance.init();

  runApp(const LottoApp());
}
